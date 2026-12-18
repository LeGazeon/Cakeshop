package com.cakeshop.service;

import com.cakeshop.dao.TestDao;

import java.sql.SQLException;
import java.util.List;
import java.util.Map;

public class TestService {
    private TestDao tDao=new TestDao();
    public List<Map<String,Object>> getUserList() {
        List<Map<String,Object>> list=null;
        try {
            list=tDao.getUserList();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    }
