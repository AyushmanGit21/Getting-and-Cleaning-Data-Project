library(dplyr)
features <- read.table("UCI HAR Dataset/features.txt", stringsAsFactors = FALSE)
activity_labels <- read.table("UCI HAR Dataset/activity_labels.txt", stringsAsFactors = FALSE)

x_train <- read.table("UCI HAR Dataset/train/X_train.txt")
y_train <- read.table("UCI HAR Dataset/train/y_train.txt")
subject_train <- read.table("UCI HAR Dataset/train/subject_train.txt")

x_test <- read.table("UCI HAR Dataset/test/X_test.txt")
y_test <- read.table("UCI HAR Dataset/test/y_test.txt")
subject_test <- read.table("UCI HAR Dataset/test/subject_test.txt")
x_data <- rbind(x_train, x_test)
y_data <- rbind(y_train, y_test)
subject_data <- rbind(subject_train, subject_test)
# Add column names
colnames(x_data) <- features$V2
colnames(y_data) <- "activity"
colnames(subject_data) <- "subject"

# Combine all data
full_data <- cbind(subject_data, y_data, x_data)

# Extract mean and std
mean_std_data <- full_data %>%
  select(subject, activity, contains("mean"), contains("std"))

# Use descriptive activity names
mean_std_data$activity <- factor(mean_std_data$activity,
                                 levels = activity_labels$V1,
                                 labels = activity_labels$V2)

# Clean variable names
colnames(mean_std_data) <- gsub("\\(\\)", "", colnames(mean_std_data))
colnames(mean_std_data) <- gsub("-", "_", colnames(mean_std_data))
colnames(mean_std_data) <- gsub("^t", "time_", colnames(mean_std_data))
colnames(mean_std_data) <- gsub("^f", "freq_", colnames(mean_std_data))

# Create tidy dataset
tidy_data <- mean_std_data %>%
  group_by(subject, activity) %>%
  summarise(across(everything(), mean), .groups = "drop")

# Save output
write.table(tidy_data, "tidy_dataset.txt", row.names = FALSE)