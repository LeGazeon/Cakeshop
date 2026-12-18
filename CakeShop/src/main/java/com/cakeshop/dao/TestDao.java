package com.cakeshop.dao;

import org.apache.commons.dbutils.QueryRunner;
import org.apache.commons.dbutils.handlers.MapListHandler;
import com.cakeshop.utils.DataSourceUtils;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class TestDao {
    public List<Map<String,Object>> getUserList() throws SQLException {
        QueryRunner r = new QueryRunner(DataSourceUtils.getDataSource());
        String sql="SELECT id, username, email FROM user";
        return r.query(sql, new MapListHandler());
    }

}
