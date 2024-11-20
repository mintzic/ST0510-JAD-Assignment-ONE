package models;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

public class ConfigModel {
	private static final String CONFIG_FILE = "../../resources/config.properties";
	private static Properties properties;
	private static ConfigModel instance;

	private ConfigModel() {
		properties = new Properties();
		loadProperties();
	}

	public static ConfigModel getInstance() {
		if (instance == null) {
			instance = new ConfigModel();
		}
		return instance;
	}

	private void loadProperties() {
		try (InputStream input = new FileInputStream(CONFIG_FILE)) {
			properties.load(input);
		} catch (IOException e) {
			throw new RuntimeException("Error loading configuration file: " + e.getMessage(), e);
		}
	}

//	For required properties - will throw exception if not found
	public String getProperty(String key) {
		String value = properties.getProperty(key);
		if (value == null) {
			throw new IllegalArgumentException("Property " + key + " not found in configuration file");
		}
		return value;
	}

//	For optional properties - uses default if not found
	public String getProperty(String key, String defaultValue) {
		return properties.getProperty(key, defaultValue);
	}

	public void reload() {
		loadProperties();
	}
}
