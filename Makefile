BUILD_DIR=build

.PHONY: build rebuild run clean

build:
	cmake --build $(BUILD_DIR) -j

rebuild:
	rm -rf $(BUILD_DIR)
	cmake -S . -B $(BUILD_DIR)
	cmake --build $(BUILD_DIR) -j

run:
	./$(BUILD_DIR)/demo

clean:
	rm -rf $(BUILD_DIR)
