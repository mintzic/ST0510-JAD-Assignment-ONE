package models;

import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

public class ConfigModel {
	private static final String CONFIG_FILE = "config.properties";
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
		// Use ClassLoader to load the resource from the classpath
		try (InputStream input = Thread.currentThread().getContextClassLoader().getResourceAsStream(CONFIG_FILE)) {
			if (input == null) {
				throw new RuntimeException("Cannot find " + CONFIG_FILE + " in classpath");
			}
			properties.load(input);
		} catch (IOException e) {
			throw new RuntimeException("Error loading configuration file: " + e.getMessage(), e);
		}
	}

	// For required properties - will throw exception if not found
	public String getProperty(String key) {
		String value = properties.getProperty(key);
		if (value == null) {
			throw new IllegalArgumentException("Property " + key + " not found in configuration file");
		}
		return value;
	}

	// For optional properties - uses default if not found
	public String getProperty(String key, String defaultValue) {
		return properties.getProperty(key, defaultValue);
	}

	public void reload() {
		loadProperties();
	}
}