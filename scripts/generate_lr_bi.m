function generate_lr_bi()
    up_scale = 4;
    mod_scale = 4;
    idx = 0;
    
    data_path = 'E:\Python_projects\TecoGAN-PyTorch-main\data\REDS\Raw\';

    % Check if folder exists
    if exist(data_path, 'dir') ~= 7
        error('Error: Folder does not exist! Check the path: %s', data_path);
    end

    % Get subfolders inside 'Raw'
    subfolders = dir(data_path);
    subfolders = subfolders([subfolders.isdir]); % Keep only directories
    subfolders = subfolders(~ismember({subfolders.name}, {'.', '..'})); % Remove '.' and '..'

    % Initialize filepaths as a **cell array**
    filepaths = {};

    % Loop through each subfolder and collect PNG file paths
    for i = 1:length(subfolders)
        folder_path = fullfile(data_path, subfolders(i).name);

        % Get all PNG files in the folder
        png_files = dir(fullfile(folder_path, '*.png'));

        if isempty(png_files)
            fprintf('No PNG files found in %s\n', folder_path);
        else
            fprintf('Found %d PNG files in %s\n', length(png_files), folder_path);
            
            % Store files as a cell array
            for j = 1:length(png_files)
                filepaths{end+1} = fullfile(folder_path, png_files(j).name);
            end
        end
    end

    % If no files were found, exit
    if isempty(filepaths)
        error('No PNG files found in any subfolders of %s', data_path);
    end

    % Process each file
    for i = 1:length(filepaths)
        % Extract file name and folder
        [folder_path, imname, ext] = fileparts(filepaths{i});  % **FIXED**

        % Define output directories
        save_lr_folder = strrep(folder_path, 'Raw', 'Bicubic4xLR');
        save_bi_folder = strrep(folder_path, 'Raw', 'Bicubic4xBI');

        % Create output directories if they don’t exist
        if exist(save_lr_folder, 'dir') ~= 7
            mkdir(save_lr_folder);
        end

        if exist(save_bi_folder, 'dir') ~= 7
            mkdir(save_bi_folder);
        end

        % Read image
        img = imread(fullfile(folder_path, [imname, ext]));
        img = im2double(img);

        % Crop image
        img = modcrop(img, mod_scale);  % Call external function

        % Generate LR and BI images
        im_LR = imresize(img, 1/up_scale, 'bicubic');
        im_BI = imresize(im_LR, up_scale, 'bicubic');

        % Save images
        imwrite(im2uint8(im_LR), fullfile(save_lr_folder, [imname, '.png']));
        imwrite(im2uint8(im_BI), fullfile(save_bi_folder, [imname, '.png']));

        % Print progress
        fprintf('%d\tProcessed %s\n', idx, imname);
        idx = idx + 1;
    end
end

%% modcrop function
function img = modcrop(img, modulo)
if size(img,3) == 1
    sz = size(img);
    sz = sz - mod(sz, modulo);
    img = img(1:sz(1), 1:sz(2));
else
    tmpsz = size(img);
    sz = tmpsz(1:2);
    sz = sz - mod(sz, modulo);
    img = img(1:sz(1), 1:sz(2),:);
end
end