; Self-hosted bare-metal Thompson-PikeVM regex engine (compiled from crates/omni_runtime/src/omni_regex.omni)

@.str.re_0 = private unnamed_addr constant [1 x i8] c"\00", align 1
@.str.re_1 = private unnamed_addr constant [10 x i8] c"Exception\00", align 1
@.str.re_2 = private unnamed_addr constant [18 x i8] c"ZeroDivisionError\00", align 1
@.str.re_3 = private unnamed_addr constant [17 x i8] c"division by zero\00", align 1
@.str.re_4 = private unnamed_addr constant [2 x i8] c"a\00", align 1
@.str.re_5 = private unnamed_addr constant [2 x i8] c"b\00", align 1

define i64 @__omni_re_impl_re_byte_at(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_s_2 = alloca i8*
  %param_idx_4 = alloca i64
  store i8* null, i8** %param_s_2
  %param_unset_s_0 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_s_0 = select i1 %param_unset_s_0, i64 0, i64 %arg0
  %param_strp_s_1 = inttoptr i64 %param_dsel_s_0 to i8*
  store i8* %param_strp_s_1, i8** %param_s_2
  %param_unset_idx_3 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_idx_3 = select i1 %param_unset_idx_3, i64 0, i64 %arg1
  store i64 %param_dsel_idx_3, i64* %param_idx_4
  call void @__omni_c_return_ptr(i8* null)
  %var_str_ptr_5 = load i8*, i8** %param_s_2
  %t64_6 = load i64, i64* %param_idx_4
  %str_char_at_7 = call i8* @__omni_str_char_at(i8* %var_str_ptr_5, i64 %t64_6)
  call void @__omni_c_return_ptr(i8* %str_char_at_7)
  call void @__omni_c_return_ptr(i8* null)
  %str_ord_8 = call i64 @__omni_str_ord(i8* %str_char_at_7)
  ret i64 %str_ord_8
}

define i64 @__omni_re_impl_re_to_lower(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_c_10 = alloca i64
  %param_unset_c_9 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_c_9 = select i1 %param_unset_c_9, i64 0, i64 %arg0
  store i64 %param_dsel_c_9, i64* %param_c_10
  %t64_12 = load i64, i64* %param_c_10
  %cond_13 = icmp sge i64 %t64_12, 65
  br i1 %cond_13, label %sc_and_rhs_11, label %sc_and_short_11

sc_and_short_11:
  br label %sc_and_merge_11

sc_and_rhs_11:
  %t64_14 = load i64, i64* %param_c_10
  %cond_15 = icmp sle i64 %t64_14, 90
  br label %sc_and_done_11

sc_and_done_11:
  br label %sc_and_merge_11

sc_and_merge_11:
  %and_cond_16 = phi i1 [ false, %sc_and_short_11 ], [ %cond_15, %sc_and_done_11 ]
  br i1 %and_cond_16, label %if_then_0, label %if_merge_0

if_then_0:
  %t64_17 = load i64, i64* %param_c_10
  %t_18 = add i64 %t64_17, 32
  ret i64 %t_18
if_merge_0:
  %t64_19 = load i64, i64* %param_c_10
  ret i64 %t64_19
}

define i64 @__omni_re_impl_re_is_word(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_c_21 = alloca i64
  %param_unset_c_20 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_c_20 = select i1 %param_unset_c_20, i64 0, i64 %arg0
  store i64 %param_dsel_c_20, i64* %param_c_21
  %t64_26 = load i64, i64* %param_c_21
  %cond_27 = icmp sge i64 %t64_26, 48
  br i1 %cond_27, label %sc_and_rhs_25, label %sc_and_short_25

sc_and_short_25:
  br label %sc_and_merge_25

sc_and_rhs_25:
  %t64_28 = load i64, i64* %param_c_21
  %cond_29 = icmp sle i64 %t64_28, 57
  br label %sc_and_done_25

sc_and_done_25:
  br label %sc_and_merge_25

sc_and_merge_25:
  %and_cond_30 = phi i1 [ false, %sc_and_short_25 ], [ %cond_29, %sc_and_done_25 ]
  br i1 %and_cond_30, label %sc_or_short_24, label %sc_or_rhs_24

sc_or_short_24:
  br label %sc_or_merge_24

sc_or_rhs_24:
  %t64_32 = load i64, i64* %param_c_21
  %cond_33 = icmp sge i64 %t64_32, 65
  br i1 %cond_33, label %sc_and_rhs_31, label %sc_and_short_31

sc_and_short_31:
  br label %sc_and_merge_31

sc_and_rhs_31:
  %t64_34 = load i64, i64* %param_c_21
  %cond_35 = icmp sle i64 %t64_34, 90
  br label %sc_and_done_31

sc_and_done_31:
  br label %sc_and_merge_31

sc_and_merge_31:
  %and_cond_36 = phi i1 [ false, %sc_and_short_31 ], [ %cond_35, %sc_and_done_31 ]
  br label %sc_or_done_24

sc_or_done_24:
  br label %sc_or_merge_24

sc_or_merge_24:
  %or_cond_37 = phi i1 [ true, %sc_or_short_24 ], [ %and_cond_36, %sc_or_done_24 ]
  br i1 %or_cond_37, label %sc_or_short_23, label %sc_or_rhs_23

sc_or_short_23:
  br label %sc_or_merge_23

sc_or_rhs_23:
  %t64_39 = load i64, i64* %param_c_21
  %cond_40 = icmp sge i64 %t64_39, 97
  br i1 %cond_40, label %sc_and_rhs_38, label %sc_and_short_38

sc_and_short_38:
  br label %sc_and_merge_38

sc_and_rhs_38:
  %t64_41 = load i64, i64* %param_c_21
  %cond_42 = icmp sle i64 %t64_41, 122
  br label %sc_and_done_38

sc_and_done_38:
  br label %sc_and_merge_38

sc_and_merge_38:
  %and_cond_43 = phi i1 [ false, %sc_and_short_38 ], [ %cond_42, %sc_and_done_38 ]
  br label %sc_or_done_23

sc_or_done_23:
  br label %sc_or_merge_23

sc_or_merge_23:
  %or_cond_44 = phi i1 [ true, %sc_or_short_23 ], [ %and_cond_43, %sc_or_done_23 ]
  br i1 %or_cond_44, label %sc_or_short_22, label %sc_or_rhs_22

sc_or_short_22:
  br label %sc_or_merge_22

sc_or_rhs_22:
  %t64_45 = load i64, i64* %param_c_21
  %cond_46 = icmp eq i64 %t64_45, 95
  br label %sc_or_done_22

sc_or_done_22:
  br label %sc_or_merge_22

sc_or_merge_22:
  %or_cond_47 = phi i1 [ true, %sc_or_short_22 ], [ %cond_46, %sc_or_done_22 ]
  br i1 %or_cond_47, label %if_then_1, label %if_merge_1

if_then_1:
  ret i64 1
if_merge_1:
  ret i64 0
}

define i64 @__omni_re_impl_re_hex_val(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_c_49 = alloca i64
  %param_unset_c_48 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_c_48 = select i1 %param_unset_c_48, i64 0, i64 %arg0
  store i64 %param_dsel_c_48, i64* %param_c_49
  %t64_51 = load i64, i64* %param_c_49
  %cond_52 = icmp sge i64 %t64_51, 48
  br i1 %cond_52, label %sc_and_rhs_50, label %sc_and_short_50

sc_and_short_50:
  br label %sc_and_merge_50

sc_and_rhs_50:
  %t64_53 = load i64, i64* %param_c_49
  %cond_54 = icmp sle i64 %t64_53, 57
  br label %sc_and_done_50

sc_and_done_50:
  br label %sc_and_merge_50

sc_and_merge_50:
  %and_cond_55 = phi i1 [ false, %sc_and_short_50 ], [ %cond_54, %sc_and_done_50 ]
  br i1 %and_cond_55, label %if_then_2, label %if_merge_2

if_then_2:
  %t64_56 = load i64, i64* %param_c_49
  %t_57 = sub i64 %t64_56, 48
  ret i64 %t_57
if_merge_2:
  %t64_59 = load i64, i64* %param_c_49
  %cond_60 = icmp sge i64 %t64_59, 65
  br i1 %cond_60, label %sc_and_rhs_58, label %sc_and_short_58

sc_and_short_58:
  br label %sc_and_merge_58

sc_and_rhs_58:
  %t64_61 = load i64, i64* %param_c_49
  %cond_62 = icmp sle i64 %t64_61, 70
  br label %sc_and_done_58

sc_and_done_58:
  br label %sc_and_merge_58

sc_and_merge_58:
  %and_cond_63 = phi i1 [ false, %sc_and_short_58 ], [ %cond_62, %sc_and_done_58 ]
  br i1 %and_cond_63, label %if_then_3, label %if_merge_3

if_then_3:
  %t64_64 = load i64, i64* %param_c_49
  %t_65 = sub i64 %t64_64, 55
  ret i64 %t_65
if_merge_3:
  %t64_67 = load i64, i64* %param_c_49
  %cond_68 = icmp sge i64 %t64_67, 97
  br i1 %cond_68, label %sc_and_rhs_66, label %sc_and_short_66

sc_and_short_66:
  br label %sc_and_merge_66

sc_and_rhs_66:
  %t64_69 = load i64, i64* %param_c_49
  %cond_70 = icmp sle i64 %t64_69, 102
  br label %sc_and_done_66

sc_and_done_66:
  br label %sc_and_merge_66

sc_and_merge_66:
  %and_cond_71 = phi i1 [ false, %sc_and_short_66 ], [ %cond_70, %sc_and_done_66 ]
  br i1 %and_cond_71, label %if_then_4, label %if_merge_4

if_then_4:
  %t64_72 = load i64, i64* %param_c_49
  %t_73 = sub i64 %t64_72, 87
  ret i64 %t_73
if_merge_4:
  ret i64 -1
}

define i64 @__omni_re_impl_re_emit(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_code_76 = alloca i8*
  %param_op_78 = alloca i64
  %param_a1_80 = alloca i64
  %param_a2_82 = alloca i64
  %var_pc_87 = alloca i64
  store i8* null, i8** %param_code_76
  %param_unset_code_74 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_code_74 = select i1 %param_unset_code_74, i64 0, i64 %arg0
  %ptr_cast_code_75 = inttoptr i64 %param_dsel_code_74 to i8*
  store i8* %ptr_cast_code_75, i8** %param_code_76
  %param_unset_op_77 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_op_77 = select i1 %param_unset_op_77, i64 0, i64 %arg1
  store i64 %param_dsel_op_77, i64* %param_op_78
  %param_unset_a1_79 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_a1_79 = select i1 %param_unset_a1_79, i64 0, i64 %arg2
  store i64 %param_dsel_a1_79, i64* %param_a1_80
  %param_unset_a2_81 = icmp eq i64 %arg3, -581005069656919554
  %param_dsel_a2_81 = select i1 %param_unset_a2_81, i64 0, i64 %arg3
  store i64 %param_dsel_a2_81, i64* %param_a2_82
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_83 = load i8*, i8** %param_code_76
  %len_res_84 = call i64 @__omni_slice_len(i8* %col_ptr_83)
  %div_zero_86 = icmp eq i64 3, 0
  br i1 %div_zero_86, label %div_throw_86, label %div_ok_86

div_throw_86:
  %zde_ty_86 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_86 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_86, i8* %zde_msg_86)
  unreachable

div_ok_86:
  %div_res_86 = sdiv i64 %len_res_84, 3
  store i64 %div_res_86, i64* %var_pc_87
  %slice_load_88 = load i8*, i8** %param_code_76
  %t64_89 = load i64, i64* %param_op_78
  call void @__omni_slice_append_typed(i8* %slice_load_88, i64 %t64_89, i64 0)
  %slice_load_90 = load i8*, i8** %param_code_76
  %t64_91 = load i64, i64* %param_a1_80
  call void @__omni_slice_append_typed(i8* %slice_load_90, i64 %t64_91, i64 0)
  %slice_load_92 = load i8*, i8** %param_code_76
  %t64_93 = load i64, i64* %param_a2_82
  call void @__omni_slice_append_typed(i8* %slice_load_92, i64 %t64_93, i64 0)
  %t64_94 = load i64, i64* %var_pc_87
  ret i64 %t64_94
}

define i64 @__omni_re_impl_re_patch_a1(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_code_97 = alloca i8*
  %param_pc_99 = alloca i64
  %param_a1_101 = alloca i64
  store i8* null, i8** %param_code_97
  %param_unset_code_95 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_code_95 = select i1 %param_unset_code_95, i64 0, i64 %arg0
  %ptr_cast_code_96 = inttoptr i64 %param_dsel_code_95 to i8*
  store i8* %ptr_cast_code_96, i8** %param_code_97
  %param_unset_pc_98 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_pc_98 = select i1 %param_unset_pc_98, i64 0, i64 %arg1
  store i64 %param_dsel_pc_98, i64* %param_pc_99
  %param_unset_a1_100 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_a1_100 = select i1 %param_unset_a1_100, i64 0, i64 %arg2
  store i64 %param_dsel_a1_100, i64* %param_a1_101
  %col_load_102 = load i8*, i8** %param_code_97
  %t64_103 = load i64, i64* %param_a1_101
  %t64_104 = load i64, i64* %param_pc_99
  %t_105 = mul i64 %t64_104, 3
  %t_106 = add i64 %t_105, 1
  call void @__omni_slice_set(i8* %col_load_102, i64 %t_106, i64 %t64_103)
  ret i64 0
}

define i64 @__omni_re_impl_re_patch_a2(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_code_109 = alloca i8*
  %param_pc_111 = alloca i64
  %param_a2_113 = alloca i64
  store i8* null, i8** %param_code_109
  %param_unset_code_107 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_code_107 = select i1 %param_unset_code_107, i64 0, i64 %arg0
  %ptr_cast_code_108 = inttoptr i64 %param_dsel_code_107 to i8*
  store i8* %ptr_cast_code_108, i8** %param_code_109
  %param_unset_pc_110 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_pc_110 = select i1 %param_unset_pc_110, i64 0, i64 %arg1
  store i64 %param_dsel_pc_110, i64* %param_pc_111
  %param_unset_a2_112 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_a2_112 = select i1 %param_unset_a2_112, i64 0, i64 %arg2
  store i64 %param_dsel_a2_112, i64* %param_a2_113
  %col_load_114 = load i8*, i8** %param_code_109
  %t64_115 = load i64, i64* %param_a2_113
  %t64_116 = load i64, i64* %param_pc_111
  %t_117 = mul i64 %t64_116, 3
  %t_118 = add i64 %t_117, 2
  call void @__omni_slice_set(i8* %col_load_114, i64 %t_118, i64 %t64_115)
  ret i64 0
}

define i64 @__omni_re_impl_re_add_range(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_cls_data_121 = alloca i8*
  %param_count_idx_123 = alloca i64
  %param_lo_125 = alloca i64
  %param_hi_127 = alloca i64
  store i8* null, i8** %param_cls_data_121
  %param_unset_cls_data_119 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_cls_data_119 = select i1 %param_unset_cls_data_119, i64 0, i64 %arg0
  %ptr_cast_cls_data_120 = inttoptr i64 %param_dsel_cls_data_119 to i8*
  store i8* %ptr_cast_cls_data_120, i8** %param_cls_data_121
  %param_unset_count_idx_122 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_count_idx_122 = select i1 %param_unset_count_idx_122, i64 0, i64 %arg1
  store i64 %param_dsel_count_idx_122, i64* %param_count_idx_123
  %param_unset_lo_124 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_lo_124 = select i1 %param_unset_lo_124, i64 0, i64 %arg2
  store i64 %param_dsel_lo_124, i64* %param_lo_125
  %param_unset_hi_126 = icmp eq i64 %arg3, -581005069656919554
  %param_dsel_hi_126 = select i1 %param_unset_hi_126, i64 0, i64 %arg3
  store i64 %param_dsel_hi_126, i64* %param_hi_127
  %slice_load_128 = load i8*, i8** %param_cls_data_121
  %t64_129 = load i64, i64* %param_lo_125
  call void @__omni_slice_append_typed(i8* %slice_load_128, i64 %t64_129, i64 0)
  %slice_load_130 = load i8*, i8** %param_cls_data_121
  %t64_131 = load i64, i64* %param_hi_127
  call void @__omni_slice_append_typed(i8* %slice_load_130, i64 %t64_131, i64 0)
  %col_load_132 = load i8*, i8** %param_cls_data_121
  %col_ptr_133 = load i8*, i8** %param_cls_data_121
  %t64_134 = load i64, i64* %param_count_idx_123
  %slice_get_135 = call i64 @__omni_slice_get(i8* %col_ptr_133, i64 %t64_134)
  %t_136 = add i64 %slice_get_135, 1
  %t64_137 = load i64, i64* %param_count_idx_123
  call void @__omni_slice_set(i8* %col_load_132, i64 %t64_137, i64 %t_136)
  ret i64 0
}

define i64 @__omni_re_impl_re_add_escape_class(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_cls_data_140 = alloca i8*
  %param_count_idx_142 = alloca i64
  %param_esc_144 = alloca i64
  store i8* null, i8** %param_cls_data_140
  %param_unset_cls_data_138 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_cls_data_138 = select i1 %param_unset_cls_data_138, i64 0, i64 %arg0
  %ptr_cast_cls_data_139 = inttoptr i64 %param_dsel_cls_data_138 to i8*
  store i8* %ptr_cast_cls_data_139, i8** %param_cls_data_140
  %param_unset_count_idx_141 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_count_idx_141 = select i1 %param_unset_count_idx_141, i64 0, i64 %arg1
  store i64 %param_dsel_count_idx_141, i64* %param_count_idx_142
  %param_unset_esc_143 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_esc_143 = select i1 %param_unset_esc_143, i64 0, i64 %arg2
  store i64 %param_dsel_esc_143, i64* %param_esc_144
  %t64_145 = load i64, i64* %param_esc_144
  %cond_146 = icmp eq i64 %t64_145, 100
  br i1 %cond_146, label %if_then_5, label %if_merge_5

if_then_5:
  %slice_ptr_147 = load i8*, i8** %param_cls_data_140
  %p2i64_148 = ptrtoint i8* %slice_ptr_147 to i64
  %t64_149 = load i64, i64* %param_count_idx_142
  %fn_ret_150 = call i64 @__omni_re_impl_re_add_range(i64 %p2i64_148, i64 %t64_149, i64 48, i64 57, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_5:
  %t64_151 = load i64, i64* %param_esc_144
  %cond_152 = icmp eq i64 %t64_151, 119
  br i1 %cond_152, label %if_then_6, label %if_merge_6

if_then_6:
  %slice_ptr_153 = load i8*, i8** %param_cls_data_140
  %p2i64_154 = ptrtoint i8* %slice_ptr_153 to i64
  %t64_155 = load i64, i64* %param_count_idx_142
  %fn_ret_156 = call i64 @__omni_re_impl_re_add_range(i64 %p2i64_154, i64 %t64_155, i64 48, i64 57, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_157 = load i8*, i8** %param_cls_data_140
  %p2i64_158 = ptrtoint i8* %slice_ptr_157 to i64
  %t64_159 = load i64, i64* %param_count_idx_142
  %fn_ret_160 = call i64 @__omni_re_impl_re_add_range(i64 %p2i64_158, i64 %t64_159, i64 65, i64 90, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_161 = load i8*, i8** %param_cls_data_140
  %p2i64_162 = ptrtoint i8* %slice_ptr_161 to i64
  %t64_163 = load i64, i64* %param_count_idx_142
  %fn_ret_164 = call i64 @__omni_re_impl_re_add_range(i64 %p2i64_162, i64 %t64_163, i64 97, i64 122, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_165 = load i8*, i8** %param_cls_data_140
  %p2i64_166 = ptrtoint i8* %slice_ptr_165 to i64
  %t64_167 = load i64, i64* %param_count_idx_142
  %fn_ret_168 = call i64 @__omni_re_impl_re_add_range(i64 %p2i64_166, i64 %t64_167, i64 95, i64 95, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_6:
  %t64_169 = load i64, i64* %param_esc_144
  %cond_170 = icmp eq i64 %t64_169, 115
  br i1 %cond_170, label %if_then_7, label %if_merge_7

if_then_7:
  %slice_ptr_171 = load i8*, i8** %param_cls_data_140
  %p2i64_172 = ptrtoint i8* %slice_ptr_171 to i64
  %t64_173 = load i64, i64* %param_count_idx_142
  %fn_ret_174 = call i64 @__omni_re_impl_re_add_range(i64 %p2i64_172, i64 %t64_173, i64 32, i64 32, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_175 = load i8*, i8** %param_cls_data_140
  %p2i64_176 = ptrtoint i8* %slice_ptr_175 to i64
  %t64_177 = load i64, i64* %param_count_idx_142
  %fn_ret_178 = call i64 @__omni_re_impl_re_add_range(i64 %p2i64_176, i64 %t64_177, i64 9, i64 13, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_7:
  ret i64 0
}

define i64 @__omni_re_impl_re_unescape_byte(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_pat_181 = alloca i8*
  %param_plen_183 = alloca i64
  %param_state_186 = alloca i8*
  %var_p_189 = alloca i64
  %var_c_197 = alloca i64
  %var_h1_225 = alloca i64
  %var_h2_232 = alloca i64
  %padd_res_p_245 = alloca i64
  %padd_idx_p_245 = alloca i64
  store i8* null, i8** %param_pat_181
  store i8* null, i8** %param_state_186
  %param_unset_pat_179 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_pat_179 = select i1 %param_unset_pat_179, i64 0, i64 %arg0
  %param_strp_pat_180 = inttoptr i64 %param_dsel_pat_179 to i8*
  store i8* %param_strp_pat_180, i8** %param_pat_181
  %param_unset_plen_182 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_plen_182 = select i1 %param_unset_plen_182, i64 0, i64 %arg1
  store i64 %param_dsel_plen_182, i64* %param_plen_183
  %param_unset_state_184 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_state_184 = select i1 %param_unset_state_184, i64 0, i64 %arg2
  %ptr_cast_state_185 = inttoptr i64 %param_dsel_state_184 to i8*
  store i8* %ptr_cast_state_185, i8** %param_state_186
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_187 = load i8*, i8** %param_state_186
  %slice_get_188 = call i64 @__omni_slice_get(i8* %col_ptr_187, i64 0)
  store i64 %slice_get_188, i64* %var_p_189
  %t64_190 = load i64, i64* %var_p_189
  %t64_191 = load i64, i64* %param_plen_183
  %cond_192 = icmp sge i64 %t64_190, %t64_191
  br i1 %cond_192, label %if_then_8, label %if_merge_8

if_then_8:
  ret i64 92
if_merge_8:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_193 = load i8*, i8** %param_pat_181
  %p2i64_194 = ptrtoint i8* %ptr_ld_193 to i64
  %t64_195 = load i64, i64* %var_p_189
  %fn_ret_196 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_194, i64 %t64_195, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_196, i64* %var_c_197
  %col_load_198 = load i8*, i8** %param_state_186
  %t64_199 = load i64, i64* %var_p_189
  %t_200 = add i64 %t64_199, 1
  call void @__omni_slice_set(i8* %col_load_198, i64 0, i64 %t_200)
  %t64_201 = load i64, i64* %var_c_197
  %cond_202 = icmp eq i64 %t64_201, 110
  br i1 %cond_202, label %if_then_9, label %if_merge_9

if_then_9:
  ret i64 10
if_merge_9:
  %t64_203 = load i64, i64* %var_c_197
  %cond_204 = icmp eq i64 %t64_203, 114
  br i1 %cond_204, label %if_then_10, label %if_merge_10

if_then_10:
  ret i64 13
if_merge_10:
  %t64_205 = load i64, i64* %var_c_197
  %cond_206 = icmp eq i64 %t64_205, 116
  br i1 %cond_206, label %if_then_11, label %if_merge_11

if_then_11:
  ret i64 9
if_merge_11:
  %t64_207 = load i64, i64* %var_c_197
  %cond_208 = icmp eq i64 %t64_207, 102
  br i1 %cond_208, label %if_then_12, label %if_merge_12

if_then_12:
  ret i64 12
if_merge_12:
  %t64_209 = load i64, i64* %var_c_197
  %cond_210 = icmp eq i64 %t64_209, 118
  br i1 %cond_210, label %if_then_13, label %if_merge_13

if_then_13:
  ret i64 11
if_merge_13:
  %t64_212 = load i64, i64* %var_c_197
  %cond_213 = icmp eq i64 %t64_212, 120
  br i1 %cond_213, label %sc_and_rhs_211, label %sc_and_short_211

sc_and_short_211:
  br label %sc_and_merge_211

sc_and_rhs_211:
  %t64_214 = load i64, i64* %var_p_189
  %t_215 = add i64 %t64_214, 2
  %t64_216 = load i64, i64* %param_plen_183
  %cond_217 = icmp slt i64 %t_215, %t64_216
  br label %sc_and_done_211

sc_and_done_211:
  br label %sc_and_merge_211

sc_and_merge_211:
  %and_cond_218 = phi i1 [ false, %sc_and_short_211 ], [ %cond_217, %sc_and_done_211 ]
  br i1 %and_cond_218, label %if_then_14, label %if_merge_14

if_then_14:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_219 = load i8*, i8** %param_pat_181
  %p2i64_220 = ptrtoint i8* %ptr_ld_219 to i64
  %t64_221 = load i64, i64* %var_p_189
  %t_222 = add i64 %t64_221, 1
  %fn_ret_223 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_220, i64 %t_222, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %fn_ret_224 = call i64 @__omni_re_impl_re_hex_val(i64 %fn_ret_223, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_224, i64* %var_h1_225
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_226 = load i8*, i8** %param_pat_181
  %p2i64_227 = ptrtoint i8* %ptr_ld_226 to i64
  %t64_228 = load i64, i64* %var_p_189
  %t_229 = add i64 %t64_228, 2
  %fn_ret_230 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_227, i64 %t_229, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %fn_ret_231 = call i64 @__omni_re_impl_re_hex_val(i64 %fn_ret_230, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_231, i64* %var_h2_232
  %t64_234 = load i64, i64* %var_h1_225
  %cond_235 = icmp sge i64 %t64_234, 0
  br i1 %cond_235, label %sc_and_rhs_233, label %sc_and_short_233

sc_and_short_233:
  br label %sc_and_merge_233

sc_and_rhs_233:
  %t64_236 = load i64, i64* %var_h2_232
  %cond_237 = icmp sge i64 %t64_236, 0
  br label %sc_and_done_233

sc_and_done_233:
  br label %sc_and_merge_233

sc_and_merge_233:
  %and_cond_238 = phi i1 [ false, %sc_and_short_233 ], [ %cond_237, %sc_and_done_233 ]
  br i1 %and_cond_238, label %if_then_15, label %if_merge_15

if_then_15:
  %col_load_239 = load i8*, i8** %param_state_186
  %t64_240 = load i64, i64* %var_p_189
  %t_241 = add i64 %t64_240, 3
  call void @__omni_slice_set(i8* %col_load_239, i64 0, i64 %t_241)
  %t64_242 = load i64, i64* %var_h1_225
  %t_243 = mul i64 %t64_242, 16
  %t64_244 = load i64, i64* %var_h2_232
  %padd_lp_245 = inttoptr i64 %t_243 to i8*
  %padd_rp_245 = inttoptr i64 %t64_244 to i8*
  %padd_lk_245 = call i64 @__omni_ptr_kind(i8* %padd_lp_245)
  %padd_rk_245 = call i64 @__omni_ptr_kind(i8* %padd_rp_245)
  %padd_sll_245 = icmp eq i64 %padd_lk_245, 1
  %padd_slr_245 = icmp eq i64 %padd_rk_245, 1
  %padd_bsl_245 = and i1 %padd_sll_245, %padd_slr_245
  br i1 %padd_bsl_245, label %padd_sl_245, label %padd_chk_st_245

padd_sl_245:
  %padd_ll_245 = call i64 @__omni_slice_len(i8* %padd_lp_245)
  %padd_rl_245 = call i64 @__omni_slice_len(i8* %padd_rp_245)
  %padd_tl_245 = add i64 %padd_ll_245, %padd_rl_245
  %padd_cap_245 = add i64 %padd_tl_245, 4
  %padd_out_sl_245 = call i8* @__omni_slice_create(i64 %padd_cap_245)
  store i64 0, i64* %padd_idx_p_245
  br label %padd_sl_l1_245

padd_sl_l1_245:
  %padd_i1_245 = load i64, i64* %padd_idx_p_245
  %padd_c1_245 = icmp slt i64 %padd_i1_245, %padd_ll_245
  br i1 %padd_c1_245, label %padd_sl_b1_245, label %padd_sl_l2_init_245

padd_sl_b1_245:
  %padd_e1_245 = call i64 @__omni_slice_get(i8* %padd_lp_245, i64 %padd_i1_245)
  call void @__omni_slice_append(i8* %padd_out_sl_245, i64 %padd_e1_245)
  %padd_n1_245 = add i64 %padd_i1_245, 1
  store i64 %padd_n1_245, i64* %padd_idx_p_245
  br label %padd_sl_l1_245

padd_sl_l2_init_245:
  store i64 0, i64* %padd_idx_p_245
  br label %padd_sl_l2_245

padd_sl_l2_245:
  %padd_i2_245 = load i64, i64* %padd_idx_p_245
  %padd_c2_245 = icmp slt i64 %padd_i2_245, %padd_rl_245
  br i1 %padd_c2_245, label %padd_sl_b2_245, label %padd_sl_end_245

padd_sl_b2_245:
  %padd_e2_245 = call i64 @__omni_slice_get(i8* %padd_rp_245, i64 %padd_i2_245)
  call void @__omni_slice_append(i8* %padd_out_sl_245, i64 %padd_e2_245)
  %padd_n2_245 = add i64 %padd_i2_245, 1
  store i64 %padd_n2_245, i64* %padd_idx_p_245
  br label %padd_sl_l2_245

padd_sl_end_245:
  call void @__omni_c_return_ptr(i8* %padd_out_sl_245)
  %padd_sl64_245 = ptrtoint i8* %padd_out_sl_245 to i64
  store i64 %padd_sl64_245, i64* %padd_res_p_245
  br label %padd_done_245

padd_chk_st_245:
  %padd_stl_245 = icmp eq i64 %padd_lk_245, 6
  %padd_str_245 = icmp eq i64 %padd_rk_245, 6
  %padd_bst_245 = and i1 %padd_stl_245, %padd_str_245
  br i1 %padd_bst_245, label %padd_st_245, label %padd_int_245

padd_st_245:
  %padd_sc_245 = call i8* @__omni_str_concat(i8* %padd_lp_245, i8* %padd_rp_245)
  call void @__omni_c_return_ptr(i8* %padd_sc_245)
  %padd_st64_245 = ptrtoint i8* %padd_sc_245 to i64
  store i64 %padd_st64_245, i64* %padd_res_p_245
  br label %padd_done_245

padd_int_245:
  %padd_iv_245 = add i64 %t_243, %t64_244
  store i64 %padd_iv_245, i64* %padd_res_p_245
  br label %padd_done_245

padd_done_245:
  %padd_out_245 = load i64, i64* %padd_res_p_245
  ret i64 %padd_out_245
if_merge_15:
  br label %if_merge_14

if_merge_14:
  %t64_246 = load i64, i64* %var_c_197
  ret i64 %t64_246
}

define i64 @__omni_re_impl_re_parse_char_class(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_pat_249 = alloca i8*
  %param_plen_251 = alloca i64
  %param_state_254 = alloca i8*
  %param_cls_data_257 = alloca i8*
  %param_code_260 = alloca i8*
  %var_c_off_263 = alloca i64
  %var_negated_265 = alloca i64
  %var_first_282 = alloca i64
  %var_c_292 = alloca i64
  %var_lo_303 = alloca i64
  %var_was_shorthand_304 = alloca i64
  %var_nc_320 = alloca i64
  %var_hi_379 = alloca i64
  store i8* null, i8** %param_pat_249
  store i8* null, i8** %param_state_254
  store i8* null, i8** %param_cls_data_257
  store i8* null, i8** %param_code_260
  %param_unset_pat_247 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_pat_247 = select i1 %param_unset_pat_247, i64 0, i64 %arg0
  %param_strp_pat_248 = inttoptr i64 %param_dsel_pat_247 to i8*
  store i8* %param_strp_pat_248, i8** %param_pat_249
  %param_unset_plen_250 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_plen_250 = select i1 %param_unset_plen_250, i64 0, i64 %arg1
  store i64 %param_dsel_plen_250, i64* %param_plen_251
  %param_unset_state_252 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_state_252 = select i1 %param_unset_state_252, i64 0, i64 %arg2
  %ptr_cast_state_253 = inttoptr i64 %param_dsel_state_252 to i8*
  store i8* %ptr_cast_state_253, i8** %param_state_254
  %param_unset_cls_data_255 = icmp eq i64 %arg3, -581005069656919554
  %param_dsel_cls_data_255 = select i1 %param_unset_cls_data_255, i64 0, i64 %arg3
  %ptr_cast_cls_data_256 = inttoptr i64 %param_dsel_cls_data_255 to i8*
  store i8* %ptr_cast_cls_data_256, i8** %param_cls_data_257
  %param_unset_code_258 = icmp eq i64 %arg4, -581005069656919554
  %param_dsel_code_258 = select i1 %param_unset_code_258, i64 0, i64 %arg4
  %ptr_cast_code_259 = inttoptr i64 %param_dsel_code_258 to i8*
  store i8* %ptr_cast_code_259, i8** %param_code_260
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_261 = load i8*, i8** %param_cls_data_257
  %len_res_262 = call i64 @__omni_slice_len(i8* %col_ptr_261)
  store i64 %len_res_262, i64* %var_c_off_263
  %slice_load_264 = load i8*, i8** %param_cls_data_257
  call void @__omni_slice_append_typed(i8* %slice_load_264, i64 0, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_negated_265
  %col_ptr_267 = load i8*, i8** %param_state_254
  %slice_get_268 = call i64 @__omni_slice_get(i8* %col_ptr_267, i64 0)
  %t64_269 = load i64, i64* %param_plen_251
  %cond_270 = icmp slt i64 %slice_get_268, %t64_269
  br i1 %cond_270, label %sc_and_rhs_266, label %sc_and_short_266

sc_and_short_266:
  br label %sc_and_merge_266

sc_and_rhs_266:
  %ptr_ld_271 = load i8*, i8** %param_pat_249
  %p2i64_272 = ptrtoint i8* %ptr_ld_271 to i64
  %col_ptr_273 = load i8*, i8** %param_state_254
  %slice_get_274 = call i64 @__omni_slice_get(i8* %col_ptr_273, i64 0)
  %fn_ret_275 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_272, i64 %slice_get_274, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_276 = icmp eq i64 %fn_ret_275, 94
  br label %sc_and_done_266

sc_and_done_266:
  br label %sc_and_merge_266

sc_and_merge_266:
  %and_cond_277 = phi i1 [ false, %sc_and_short_266 ], [ %cond_276, %sc_and_done_266 ]
  br i1 %and_cond_277, label %if_then_16, label %if_merge_16

if_then_16:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_negated_265
  %col_load_278 = load i8*, i8** %param_state_254
  %col_ptr_279 = load i8*, i8** %param_state_254
  %slice_get_280 = call i64 @__omni_slice_get(i8* %col_ptr_279, i64 0)
  %t_281 = add i64 %slice_get_280, 1
  call void @__omni_slice_set(i8* %col_load_278, i64 0, i64 %t_281)
  br label %if_merge_16

if_merge_16:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_first_282
  br label %while_cond_17

while_cond_17:
  %col_ptr_283 = load i8*, i8** %param_state_254
  %slice_get_284 = call i64 @__omni_slice_get(i8* %col_ptr_283, i64 0)
  %t64_285 = load i64, i64* %param_plen_251
  %cond_286 = icmp slt i64 %slice_get_284, %t64_285
  br i1 %cond_286, label %while_body_17, label %while_exit_17

while_body_17:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_287 = load i8*, i8** %param_pat_249
  %p2i64_288 = ptrtoint i8* %ptr_ld_287 to i64
  %col_ptr_289 = load i8*, i8** %param_state_254
  %slice_get_290 = call i64 @__omni_slice_get(i8* %col_ptr_289, i64 0)
  %fn_ret_291 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_288, i64 %slice_get_290, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_291, i64* %var_c_292
  %t64_294 = load i64, i64* %var_c_292
  %cond_295 = icmp eq i64 %t64_294, 93
  br i1 %cond_295, label %sc_and_rhs_293, label %sc_and_short_293

sc_and_short_293:
  br label %sc_and_merge_293

sc_and_rhs_293:
  %t64_296 = load i64, i64* %var_first_282
  %cond_297 = icmp eq i64 %t64_296, 0
  br label %sc_and_done_293

sc_and_done_293:
  br label %sc_and_merge_293

sc_and_merge_293:
  %and_cond_298 = phi i1 [ false, %sc_and_short_293 ], [ %cond_297, %sc_and_done_293 ]
  br i1 %and_cond_298, label %if_then_18, label %if_merge_18

if_then_18:
  %col_load_299 = load i8*, i8** %param_state_254
  %col_ptr_300 = load i8*, i8** %param_state_254
  %slice_get_301 = call i64 @__omni_slice_get(i8* %col_ptr_300, i64 0)
  %t_302 = add i64 %slice_get_301, 1
  call void @__omni_slice_set(i8* %col_load_299, i64 0, i64 %t_302)
  br label %while_exit_17
if_merge_18:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_first_282
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_lo_303
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_was_shorthand_304
  %t64_305 = load i64, i64* %var_c_292
  %cond_306 = icmp eq i64 %t64_305, 92
  br i1 %cond_306, label %if_then_19, label %if_else_19

if_then_19:
  %col_load_307 = load i8*, i8** %param_state_254
  %col_ptr_308 = load i8*, i8** %param_state_254
  %slice_get_309 = call i64 @__omni_slice_get(i8* %col_ptr_308, i64 0)
  %t_310 = add i64 %slice_get_309, 1
  call void @__omni_slice_set(i8* %col_load_307, i64 0, i64 %t_310)
  %col_ptr_311 = load i8*, i8** %param_state_254
  %slice_get_312 = call i64 @__omni_slice_get(i8* %col_ptr_311, i64 0)
  %t64_313 = load i64, i64* %param_plen_251
  %cond_314 = icmp slt i64 %slice_get_312, %t64_313
  br i1 %cond_314, label %if_then_20, label %if_else_20

if_then_20:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_315 = load i8*, i8** %param_pat_249
  %p2i64_316 = ptrtoint i8* %ptr_ld_315 to i64
  %col_ptr_317 = load i8*, i8** %param_state_254
  %slice_get_318 = call i64 @__omni_slice_get(i8* %col_ptr_317, i64 0)
  %fn_ret_319 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_316, i64 %slice_get_318, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_319, i64* %var_nc_320
  %t64_323 = load i64, i64* %var_nc_320
  %cond_324 = icmp eq i64 %t64_323, 100
  br i1 %cond_324, label %sc_or_short_322, label %sc_or_rhs_322

sc_or_short_322:
  br label %sc_or_merge_322

sc_or_rhs_322:
  %t64_325 = load i64, i64* %var_nc_320
  %cond_326 = icmp eq i64 %t64_325, 119
  br label %sc_or_done_322

sc_or_done_322:
  br label %sc_or_merge_322

sc_or_merge_322:
  %or_cond_327 = phi i1 [ true, %sc_or_short_322 ], [ %cond_326, %sc_or_done_322 ]
  br i1 %or_cond_327, label %sc_or_short_321, label %sc_or_rhs_321

sc_or_short_321:
  br label %sc_or_merge_321

sc_or_rhs_321:
  %t64_328 = load i64, i64* %var_nc_320
  %cond_329 = icmp eq i64 %t64_328, 115
  br label %sc_or_done_321

sc_or_done_321:
  br label %sc_or_merge_321

sc_or_merge_321:
  %or_cond_330 = phi i1 [ true, %sc_or_short_321 ], [ %cond_329, %sc_or_done_321 ]
  br i1 %or_cond_330, label %if_then_21, label %if_else_21

if_then_21:
  %col_load_331 = load i8*, i8** %param_state_254
  %col_ptr_332 = load i8*, i8** %param_state_254
  %slice_get_333 = call i64 @__omni_slice_get(i8* %col_ptr_332, i64 0)
  %t_334 = add i64 %slice_get_333, 1
  call void @__omni_slice_set(i8* %col_load_331, i64 0, i64 %t_334)
  %slice_ptr_335 = load i8*, i8** %param_cls_data_257
  %p2i64_336 = ptrtoint i8* %slice_ptr_335 to i64
  %t64_337 = load i64, i64* %var_c_off_263
  %t64_338 = load i64, i64* %var_nc_320
  %fn_ret_339 = call i64 @__omni_re_impl_re_add_escape_class(i64 %p2i64_336, i64 %t64_337, i64 %t64_338, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_was_shorthand_304
  br label %if_merge_21

if_else_21:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_340 = load i8*, i8** %param_pat_249
  %p2i64_341 = ptrtoint i8* %ptr_ld_340 to i64
  %t64_342 = load i64, i64* %param_plen_251
  %slice_ptr_343 = load i8*, i8** %param_state_254
  %p2i64_344 = ptrtoint i8* %slice_ptr_343 to i64
  %fn_ret_345 = call i64 @__omni_re_impl_re_unescape_byte(i64 %p2i64_341, i64 %t64_342, i64 %p2i64_344, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_345, i64* %var_lo_303
  br label %if_merge_21

if_merge_21:
  br label %if_merge_20

if_else_20:
  call void @__omni_c_return_ptr(i8* null)
  store i64 92, i64* %var_lo_303
  br label %if_merge_20

if_merge_20:
  br label %if_merge_19

if_else_19:
  call void @__omni_c_return_ptr(i8* null)
  %t64_346 = load i64, i64* %var_c_292
  store i64 %t64_346, i64* %var_lo_303
  %col_load_347 = load i8*, i8** %param_state_254
  %col_ptr_348 = load i8*, i8** %param_state_254
  %slice_get_349 = call i64 @__omni_slice_get(i8* %col_ptr_348, i64 0)
  %t_350 = add i64 %slice_get_349, 1
  call void @__omni_slice_set(i8* %col_load_347, i64 0, i64 %t_350)
  br label %if_merge_19

if_merge_19:
  %t64_351 = load i64, i64* %var_was_shorthand_304
  %cond_352 = icmp eq i64 %t64_351, 0
  br i1 %cond_352, label %if_then_22, label %if_merge_22

if_then_22:
  %col_ptr_355 = load i8*, i8** %param_state_254
  %slice_get_356 = call i64 @__omni_slice_get(i8* %col_ptr_355, i64 0)
  %t_357 = add i64 %slice_get_356, 1
  %t64_358 = load i64, i64* %param_plen_251
  %cond_359 = icmp slt i64 %t_357, %t64_358
  br i1 %cond_359, label %sc_and_rhs_354, label %sc_and_short_354

sc_and_short_354:
  br label %sc_and_merge_354

sc_and_rhs_354:
  %ptr_ld_360 = load i8*, i8** %param_pat_249
  %p2i64_361 = ptrtoint i8* %ptr_ld_360 to i64
  %col_ptr_362 = load i8*, i8** %param_state_254
  %slice_get_363 = call i64 @__omni_slice_get(i8* %col_ptr_362, i64 0)
  %fn_ret_364 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_361, i64 %slice_get_363, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_365 = icmp eq i64 %fn_ret_364, 45
  br label %sc_and_done_354

sc_and_done_354:
  br label %sc_and_merge_354

sc_and_merge_354:
  %and_cond_366 = phi i1 [ false, %sc_and_short_354 ], [ %cond_365, %sc_and_done_354 ]
  br i1 %and_cond_366, label %sc_and_rhs_353, label %sc_and_short_353

sc_and_short_353:
  br label %sc_and_merge_353

sc_and_rhs_353:
  %ptr_ld_367 = load i8*, i8** %param_pat_249
  %p2i64_368 = ptrtoint i8* %ptr_ld_367 to i64
  %col_ptr_369 = load i8*, i8** %param_state_254
  %slice_get_370 = call i64 @__omni_slice_get(i8* %col_ptr_369, i64 0)
  %t_371 = add i64 %slice_get_370, 1
  %fn_ret_372 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_368, i64 %t_371, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_373 = icmp ne i64 %fn_ret_372, 93
  br label %sc_and_done_353

sc_and_done_353:
  br label %sc_and_merge_353

sc_and_merge_353:
  %and_cond_374 = phi i1 [ false, %sc_and_short_353 ], [ %cond_373, %sc_and_done_353 ]
  br i1 %and_cond_374, label %if_then_23, label %if_else_23

if_then_23:
  %col_load_375 = load i8*, i8** %param_state_254
  %col_ptr_376 = load i8*, i8** %param_state_254
  %slice_get_377 = call i64 @__omni_slice_get(i8* %col_ptr_376, i64 0)
  %t_378 = add i64 %slice_get_377, 1
  call void @__omni_slice_set(i8* %col_load_375, i64 0, i64 %t_378)
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_hi_379
  %ptr_ld_380 = load i8*, i8** %param_pat_249
  %p2i64_381 = ptrtoint i8* %ptr_ld_380 to i64
  %col_ptr_382 = load i8*, i8** %param_state_254
  %slice_get_383 = call i64 @__omni_slice_get(i8* %col_ptr_382, i64 0)
  %fn_ret_384 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_381, i64 %slice_get_383, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_385 = icmp eq i64 %fn_ret_384, 92
  br i1 %cond_385, label %if_then_24, label %if_else_24

if_then_24:
  %col_load_386 = load i8*, i8** %param_state_254
  %col_ptr_387 = load i8*, i8** %param_state_254
  %slice_get_388 = call i64 @__omni_slice_get(i8* %col_ptr_387, i64 0)
  %t_389 = add i64 %slice_get_388, 1
  call void @__omni_slice_set(i8* %col_load_386, i64 0, i64 %t_389)
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_390 = load i8*, i8** %param_pat_249
  %p2i64_391 = ptrtoint i8* %ptr_ld_390 to i64
  %t64_392 = load i64, i64* %param_plen_251
  %slice_ptr_393 = load i8*, i8** %param_state_254
  %p2i64_394 = ptrtoint i8* %slice_ptr_393 to i64
  %fn_ret_395 = call i64 @__omni_re_impl_re_unescape_byte(i64 %p2i64_391, i64 %t64_392, i64 %p2i64_394, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_395, i64* %var_hi_379
  br label %if_merge_24

if_else_24:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_396 = load i8*, i8** %param_pat_249
  %p2i64_397 = ptrtoint i8* %ptr_ld_396 to i64
  %col_ptr_398 = load i8*, i8** %param_state_254
  %slice_get_399 = call i64 @__omni_slice_get(i8* %col_ptr_398, i64 0)
  %fn_ret_400 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_397, i64 %slice_get_399, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_400, i64* %var_hi_379
  %col_load_401 = load i8*, i8** %param_state_254
  %col_ptr_402 = load i8*, i8** %param_state_254
  %slice_get_403 = call i64 @__omni_slice_get(i8* %col_ptr_402, i64 0)
  %t_404 = add i64 %slice_get_403, 1
  call void @__omni_slice_set(i8* %col_load_401, i64 0, i64 %t_404)
  br label %if_merge_24

if_merge_24:
  %slice_ptr_405 = load i8*, i8** %param_cls_data_257
  %p2i64_406 = ptrtoint i8* %slice_ptr_405 to i64
  %t64_407 = load i64, i64* %var_c_off_263
  %t64_408 = load i64, i64* %var_lo_303
  %t64_409 = load i64, i64* %var_hi_379
  %fn_ret_410 = call i64 @__omni_re_impl_re_add_range(i64 %p2i64_406, i64 %t64_407, i64 %t64_408, i64 %t64_409, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_23

if_else_23:
  %slice_ptr_411 = load i8*, i8** %param_cls_data_257
  %p2i64_412 = ptrtoint i8* %slice_ptr_411 to i64
  %t64_413 = load i64, i64* %var_c_off_263
  %t64_414 = load i64, i64* %var_lo_303
  %t64_415 = load i64, i64* %var_lo_303
  %fn_ret_416 = call i64 @__omni_re_impl_re_add_range(i64 %p2i64_412, i64 %t64_413, i64 %t64_414, i64 %t64_415, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_23

if_merge_23:
  br label %if_merge_22

if_merge_22:
  br label %while_cond_17

while_exit_17:
  %t64_417 = load i64, i64* %var_negated_265
  %cond_418 = icmp eq i64 %t64_417, 1
  br i1 %cond_418, label %if_then_25, label %if_else_25

if_then_25:
  %slice_ptr_419 = load i8*, i8** %param_code_260
  %p2i64_420 = ptrtoint i8* %slice_ptr_419 to i64
  %t64_421 = load i64, i64* %var_c_off_263
  %fn_ret_422 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_420, i64 4, i64 %t64_421, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_25

if_else_25:
  %slice_ptr_423 = load i8*, i8** %param_code_260
  %p2i64_424 = ptrtoint i8* %slice_ptr_423 to i64
  %t64_425 = load i64, i64* %var_c_off_263
  %fn_ret_426 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_424, i64 3, i64 %t64_425, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_25

if_merge_25:
  ret i64 0
}

define i64 @__omni_re_impl_re_parse_atom(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_pat_429 = alloca i8*
  %param_plen_431 = alloca i64
  %param_state_434 = alloca i8*
  %param_cls_data_437 = alloca i8*
  %param_code_440 = alloca i8*
  %var_c_450 = alloca i64
  %var_is_cap_457 = alloca i64
  %var_q_483 = alloca i64
  %var_handled_q_484 = alloca i64
  %var_fc_552 = alloca i64
  %var_g_587 = alloca i64
  %var_nc_695 = alloca i64
  %var_c_off_712 = alloca i64
  %var_c_off_739 = alloca i64
  %var_b_775 = alloca i64
  store i8* null, i8** %param_pat_429
  store i8* null, i8** %param_state_434
  store i8* null, i8** %param_cls_data_437
  store i8* null, i8** %param_code_440
  %param_unset_pat_427 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_pat_427 = select i1 %param_unset_pat_427, i64 0, i64 %arg0
  %param_strp_pat_428 = inttoptr i64 %param_dsel_pat_427 to i8*
  store i8* %param_strp_pat_428, i8** %param_pat_429
  %param_unset_plen_430 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_plen_430 = select i1 %param_unset_plen_430, i64 0, i64 %arg1
  store i64 %param_dsel_plen_430, i64* %param_plen_431
  %param_unset_state_432 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_state_432 = select i1 %param_unset_state_432, i64 0, i64 %arg2
  %ptr_cast_state_433 = inttoptr i64 %param_dsel_state_432 to i8*
  store i8* %ptr_cast_state_433, i8** %param_state_434
  %param_unset_cls_data_435 = icmp eq i64 %arg3, -581005069656919554
  %param_dsel_cls_data_435 = select i1 %param_unset_cls_data_435, i64 0, i64 %arg3
  %ptr_cast_cls_data_436 = inttoptr i64 %param_dsel_cls_data_435 to i8*
  store i8* %ptr_cast_cls_data_436, i8** %param_cls_data_437
  %param_unset_code_438 = icmp eq i64 %arg4, -581005069656919554
  %param_dsel_code_438 = select i1 %param_unset_code_438, i64 0, i64 %arg4
  %ptr_cast_code_439 = inttoptr i64 %param_dsel_code_438 to i8*
  store i8* %ptr_cast_code_439, i8** %param_code_440
  %col_ptr_441 = load i8*, i8** %param_state_434
  %slice_get_442 = call i64 @__omni_slice_get(i8* %col_ptr_441, i64 0)
  %t64_443 = load i64, i64* %param_plen_431
  %cond_444 = icmp sge i64 %slice_get_442, %t64_443
  br i1 %cond_444, label %if_then_26, label %if_merge_26

if_then_26:
  ret i64 0
if_merge_26:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_445 = load i8*, i8** %param_pat_429
  %p2i64_446 = ptrtoint i8* %ptr_ld_445 to i64
  %col_ptr_447 = load i8*, i8** %param_state_434
  %slice_get_448 = call i64 @__omni_slice_get(i8* %col_ptr_447, i64 0)
  %fn_ret_449 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_446, i64 %slice_get_448, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_449, i64* %var_c_450
  %t64_451 = load i64, i64* %var_c_450
  %cond_452 = icmp eq i64 %t64_451, 40
  br i1 %cond_452, label %if_then_27, label %if_merge_27

if_then_27:
  %col_load_453 = load i8*, i8** %param_state_434
  %col_ptr_454 = load i8*, i8** %param_state_434
  %slice_get_455 = call i64 @__omni_slice_get(i8* %col_ptr_454, i64 0)
  %t_456 = add i64 %slice_get_455, 1
  call void @__omni_slice_set(i8* %col_load_453, i64 0, i64 %t_456)
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_is_cap_457
  %col_ptr_459 = load i8*, i8** %param_state_434
  %slice_get_460 = call i64 @__omni_slice_get(i8* %col_ptr_459, i64 0)
  %t64_461 = load i64, i64* %param_plen_431
  %cond_462 = icmp slt i64 %slice_get_460, %t64_461
  br i1 %cond_462, label %sc_and_rhs_458, label %sc_and_short_458

sc_and_short_458:
  br label %sc_and_merge_458

sc_and_rhs_458:
  %ptr_ld_463 = load i8*, i8** %param_pat_429
  %p2i64_464 = ptrtoint i8* %ptr_ld_463 to i64
  %col_ptr_465 = load i8*, i8** %param_state_434
  %slice_get_466 = call i64 @__omni_slice_get(i8* %col_ptr_465, i64 0)
  %fn_ret_467 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_464, i64 %slice_get_466, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_468 = icmp eq i64 %fn_ret_467, 63
  br label %sc_and_done_458

sc_and_done_458:
  br label %sc_and_merge_458

sc_and_merge_458:
  %and_cond_469 = phi i1 [ false, %sc_and_short_458 ], [ %cond_468, %sc_and_done_458 ]
  br i1 %and_cond_469, label %if_then_28, label %if_merge_28

if_then_28:
  %col_load_470 = load i8*, i8** %param_state_434
  %col_ptr_471 = load i8*, i8** %param_state_434
  %slice_get_472 = call i64 @__omni_slice_get(i8* %col_ptr_471, i64 0)
  %t_473 = add i64 %slice_get_472, 1
  call void @__omni_slice_set(i8* %col_load_470, i64 0, i64 %t_473)
  %col_ptr_474 = load i8*, i8** %param_state_434
  %slice_get_475 = call i64 @__omni_slice_get(i8* %col_ptr_474, i64 0)
  %t64_476 = load i64, i64* %param_plen_431
  %cond_477 = icmp slt i64 %slice_get_475, %t64_476
  br i1 %cond_477, label %if_then_29, label %if_merge_29

if_then_29:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_478 = load i8*, i8** %param_pat_429
  %p2i64_479 = ptrtoint i8* %ptr_ld_478 to i64
  %col_ptr_480 = load i8*, i8** %param_state_434
  %slice_get_481 = call i64 @__omni_slice_get(i8* %col_ptr_480, i64 0)
  %fn_ret_482 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_479, i64 %slice_get_481, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_482, i64* %var_q_483
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_handled_q_484
  %t64_485 = load i64, i64* %var_q_483
  %cond_486 = icmp eq i64 %t64_485, 58
  br i1 %cond_486, label %if_then_30, label %if_merge_30

if_then_30:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_is_cap_457
  %col_load_487 = load i8*, i8** %param_state_434
  %col_ptr_488 = load i8*, i8** %param_state_434
  %slice_get_489 = call i64 @__omni_slice_get(i8* %col_ptr_488, i64 0)
  %t_490 = add i64 %slice_get_489, 1
  call void @__omni_slice_set(i8* %col_load_487, i64 0, i64 %t_490)
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_handled_q_484
  br label %if_merge_30

if_merge_30:
  %t64_494 = load i64, i64* %var_handled_q_484
  %cond_495 = icmp eq i64 %t64_494, 0
  br i1 %cond_495, label %sc_and_rhs_493, label %sc_and_short_493

sc_and_short_493:
  br label %sc_and_merge_493

sc_and_rhs_493:
  %t64_496 = load i64, i64* %var_q_483
  %cond_497 = icmp eq i64 %t64_496, 80
  br label %sc_and_done_493

sc_and_done_493:
  br label %sc_and_merge_493

sc_and_merge_493:
  %and_cond_498 = phi i1 [ false, %sc_and_short_493 ], [ %cond_497, %sc_and_done_493 ]
  br i1 %and_cond_498, label %sc_and_rhs_492, label %sc_and_short_492

sc_and_short_492:
  br label %sc_and_merge_492

sc_and_rhs_492:
  %col_ptr_499 = load i8*, i8** %param_state_434
  %slice_get_500 = call i64 @__omni_slice_get(i8* %col_ptr_499, i64 0)
  %t_501 = add i64 %slice_get_500, 1
  %t64_502 = load i64, i64* %param_plen_431
  %cond_503 = icmp slt i64 %t_501, %t64_502
  br label %sc_and_done_492

sc_and_done_492:
  br label %sc_and_merge_492

sc_and_merge_492:
  %and_cond_504 = phi i1 [ false, %sc_and_short_492 ], [ %cond_503, %sc_and_done_492 ]
  br i1 %and_cond_504, label %sc_and_rhs_491, label %sc_and_short_491

sc_and_short_491:
  br label %sc_and_merge_491

sc_and_rhs_491:
  %ptr_ld_505 = load i8*, i8** %param_pat_429
  %p2i64_506 = ptrtoint i8* %ptr_ld_505 to i64
  %col_ptr_507 = load i8*, i8** %param_state_434
  %slice_get_508 = call i64 @__omni_slice_get(i8* %col_ptr_507, i64 0)
  %t_509 = add i64 %slice_get_508, 1
  %fn_ret_510 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_506, i64 %t_509, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_511 = icmp eq i64 %fn_ret_510, 60
  br label %sc_and_done_491

sc_and_done_491:
  br label %sc_and_merge_491

sc_and_merge_491:
  %and_cond_512 = phi i1 [ false, %sc_and_short_491 ], [ %cond_511, %sc_and_done_491 ]
  br i1 %and_cond_512, label %if_then_31, label %if_merge_31

if_then_31:
  %col_load_513 = load i8*, i8** %param_state_434
  %col_ptr_514 = load i8*, i8** %param_state_434
  %slice_get_515 = call i64 @__omni_slice_get(i8* %col_ptr_514, i64 0)
  %t_516 = add i64 %slice_get_515, 2
  call void @__omni_slice_set(i8* %col_load_513, i64 0, i64 %t_516)
  br label %while_cond_32

while_cond_32:
  %col_ptr_518 = load i8*, i8** %param_state_434
  %slice_get_519 = call i64 @__omni_slice_get(i8* %col_ptr_518, i64 0)
  %t64_520 = load i64, i64* %param_plen_431
  %cond_521 = icmp slt i64 %slice_get_519, %t64_520
  br i1 %cond_521, label %sc_and_rhs_517, label %sc_and_short_517

sc_and_short_517:
  br label %sc_and_merge_517

sc_and_rhs_517:
  %ptr_ld_522 = load i8*, i8** %param_pat_429
  %p2i64_523 = ptrtoint i8* %ptr_ld_522 to i64
  %col_ptr_524 = load i8*, i8** %param_state_434
  %slice_get_525 = call i64 @__omni_slice_get(i8* %col_ptr_524, i64 0)
  %fn_ret_526 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_523, i64 %slice_get_525, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_527 = icmp ne i64 %fn_ret_526, 62
  br label %sc_and_done_517

sc_and_done_517:
  br label %sc_and_merge_517

sc_and_merge_517:
  %and_cond_528 = phi i1 [ false, %sc_and_short_517 ], [ %cond_527, %sc_and_done_517 ]
  br i1 %and_cond_528, label %while_body_32, label %while_exit_32

while_body_32:
  %col_load_529 = load i8*, i8** %param_state_434
  %col_ptr_530 = load i8*, i8** %param_state_434
  %slice_get_531 = call i64 @__omni_slice_get(i8* %col_ptr_530, i64 0)
  %t_532 = add i64 %slice_get_531, 1
  call void @__omni_slice_set(i8* %col_load_529, i64 0, i64 %t_532)
  br label %while_cond_32

while_exit_32:
  %col_ptr_533 = load i8*, i8** %param_state_434
  %slice_get_534 = call i64 @__omni_slice_get(i8* %col_ptr_533, i64 0)
  %t64_535 = load i64, i64* %param_plen_431
  %cond_536 = icmp slt i64 %slice_get_534, %t64_535
  br i1 %cond_536, label %if_then_33, label %if_merge_33

if_then_33:
  %col_load_537 = load i8*, i8** %param_state_434
  %col_ptr_538 = load i8*, i8** %param_state_434
  %slice_get_539 = call i64 @__omni_slice_get(i8* %col_ptr_538, i64 0)
  %t_540 = add i64 %slice_get_539, 1
  call void @__omni_slice_set(i8* %col_load_537, i64 0, i64 %t_540)
  br label %if_merge_33

if_merge_33:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_handled_q_484
  br label %if_merge_31

if_merge_31:
  %t64_541 = load i64, i64* %var_handled_q_484
  %cond_542 = icmp eq i64 %t64_541, 0
  br i1 %cond_542, label %if_then_34, label %if_merge_34

if_then_34:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_is_cap_457
  br label %while_cond_35

while_cond_35:
  %col_ptr_543 = load i8*, i8** %param_state_434
  %slice_get_544 = call i64 @__omni_slice_get(i8* %col_ptr_543, i64 0)
  %t64_545 = load i64, i64* %param_plen_431
  %cond_546 = icmp slt i64 %slice_get_544, %t64_545
  br i1 %cond_546, label %while_body_35, label %while_exit_35

while_body_35:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_547 = load i8*, i8** %param_pat_429
  %p2i64_548 = ptrtoint i8* %ptr_ld_547 to i64
  %col_ptr_549 = load i8*, i8** %param_state_434
  %slice_get_550 = call i64 @__omni_slice_get(i8* %col_ptr_549, i64 0)
  %fn_ret_551 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_548, i64 %slice_get_550, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_551, i64* %var_fc_552
  %t64_553 = load i64, i64* %var_fc_552
  %cond_554 = icmp eq i64 %t64_553, 105
  br i1 %cond_554, label %if_then_36, label %if_merge_36

if_then_36:
  %col_load_555 = load i8*, i8** %param_state_434
  %col_ptr_556 = load i8*, i8** %param_state_434
  %slice_get_557 = call i64 @__omni_slice_get(i8* %col_ptr_556, i64 2)
  %t_558 = or i64 %slice_get_557, 2
  call void @__omni_slice_set(i8* %col_load_555, i64 2, i64 %t_558)
  br label %if_merge_36

if_merge_36:
  %t64_559 = load i64, i64* %var_fc_552
  %cond_560 = icmp eq i64 %t64_559, 109
  br i1 %cond_560, label %if_then_37, label %if_merge_37

if_then_37:
  %col_load_561 = load i8*, i8** %param_state_434
  %col_ptr_562 = load i8*, i8** %param_state_434
  %slice_get_563 = call i64 @__omni_slice_get(i8* %col_ptr_562, i64 2)
  %t_564 = or i64 %slice_get_563, 8
  call void @__omni_slice_set(i8* %col_load_561, i64 2, i64 %t_564)
  br label %if_merge_37

if_merge_37:
  %t64_565 = load i64, i64* %var_fc_552
  %cond_566 = icmp eq i64 %t64_565, 115
  br i1 %cond_566, label %if_then_38, label %if_merge_38

if_then_38:
  %col_load_567 = load i8*, i8** %param_state_434
  %col_ptr_568 = load i8*, i8** %param_state_434
  %slice_get_569 = call i64 @__omni_slice_get(i8* %col_ptr_568, i64 2)
  %t_570 = or i64 %slice_get_569, 16
  call void @__omni_slice_set(i8* %col_load_567, i64 2, i64 %t_570)
  br label %if_merge_38

if_merge_38:
  %t64_571 = load i64, i64* %var_fc_552
  %cond_572 = icmp eq i64 %t64_571, 58
  br i1 %cond_572, label %if_then_39, label %if_merge_39

if_then_39:
  %col_load_573 = load i8*, i8** %param_state_434
  %col_ptr_574 = load i8*, i8** %param_state_434
  %slice_get_575 = call i64 @__omni_slice_get(i8* %col_ptr_574, i64 0)
  %t_576 = add i64 %slice_get_575, 1
  call void @__omni_slice_set(i8* %col_load_573, i64 0, i64 %t_576)
  br label %while_exit_35
if_merge_39:
  %t64_577 = load i64, i64* %var_fc_552
  %cond_578 = icmp eq i64 %t64_577, 41
  br i1 %cond_578, label %if_then_40, label %if_merge_40

if_then_40:
  %col_load_579 = load i8*, i8** %param_state_434
  %col_ptr_580 = load i8*, i8** %param_state_434
  %slice_get_581 = call i64 @__omni_slice_get(i8* %col_ptr_580, i64 0)
  %t_582 = add i64 %slice_get_581, 1
  call void @__omni_slice_set(i8* %col_load_579, i64 0, i64 %t_582)
  ret i64 1
if_merge_40:
  %col_load_583 = load i8*, i8** %param_state_434
  %col_ptr_584 = load i8*, i8** %param_state_434
  %slice_get_585 = call i64 @__omni_slice_get(i8* %col_ptr_584, i64 0)
  %t_586 = add i64 %slice_get_585, 1
  call void @__omni_slice_set(i8* %col_load_583, i64 0, i64 %t_586)
  br label %while_cond_35

while_exit_35:
  br label %if_merge_34

if_merge_34:
  br label %if_merge_29

if_merge_29:
  br label %if_merge_28

if_merge_28:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_g_587
  %t64_588 = load i64, i64* %var_is_cap_457
  %cond_589 = icmp eq i64 %t64_588, 1
  br i1 %cond_589, label %if_then_41, label %if_merge_41

if_then_41:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_590 = load i8*, i8** %param_state_434
  %slice_get_591 = call i64 @__omni_slice_get(i8* %col_ptr_590, i64 1)
  store i64 %slice_get_591, i64* %var_g_587
  %col_load_592 = load i8*, i8** %param_state_434
  %t64_593 = load i64, i64* %var_g_587
  %t_594 = add i64 %t64_593, 1
  call void @__omni_slice_set(i8* %col_load_592, i64 1, i64 %t_594)
  %slice_ptr_595 = load i8*, i8** %param_code_440
  %p2i64_596 = ptrtoint i8* %slice_ptr_595 to i64
  %t64_597 = load i64, i64* %var_g_587
  %t_598 = mul i64 %t64_597, 2
  %fn_ret_599 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_596, i64 9, i64 %t_598, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_41

if_merge_41:
  %ptr_ld_600 = load i8*, i8** %param_pat_429
  %p2i64_601 = ptrtoint i8* %ptr_ld_600 to i64
  %t64_602 = load i64, i64* %param_plen_431
  %slice_ptr_603 = load i8*, i8** %param_state_434
  %p2i64_604 = ptrtoint i8* %slice_ptr_603 to i64
  %slice_ptr_605 = load i8*, i8** %param_cls_data_437
  %p2i64_606 = ptrtoint i8* %slice_ptr_605 to i64
  %slice_ptr_607 = load i8*, i8** %param_code_440
  %p2i64_608 = ptrtoint i8* %slice_ptr_607 to i64
  %fn_ret_609 = call i64 @__omni_re_impl_re_parse_alt(i64 %p2i64_601, i64 %t64_602, i64 %p2i64_604, i64 %p2i64_606, i64 %p2i64_608, i64 -581005069656919554)
  %col_ptr_611 = load i8*, i8** %param_state_434
  %slice_get_612 = call i64 @__omni_slice_get(i8* %col_ptr_611, i64 0)
  %t64_613 = load i64, i64* %param_plen_431
  %cond_614 = icmp slt i64 %slice_get_612, %t64_613
  br i1 %cond_614, label %sc_and_rhs_610, label %sc_and_short_610

sc_and_short_610:
  br label %sc_and_merge_610

sc_and_rhs_610:
  %ptr_ld_615 = load i8*, i8** %param_pat_429
  %p2i64_616 = ptrtoint i8* %ptr_ld_615 to i64
  %col_ptr_617 = load i8*, i8** %param_state_434
  %slice_get_618 = call i64 @__omni_slice_get(i8* %col_ptr_617, i64 0)
  %fn_ret_619 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_616, i64 %slice_get_618, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_620 = icmp eq i64 %fn_ret_619, 41
  br label %sc_and_done_610

sc_and_done_610:
  br label %sc_and_merge_610

sc_and_merge_610:
  %and_cond_621 = phi i1 [ false, %sc_and_short_610 ], [ %cond_620, %sc_and_done_610 ]
  br i1 %and_cond_621, label %if_then_42, label %if_merge_42

if_then_42:
  %col_load_622 = load i8*, i8** %param_state_434
  %col_ptr_623 = load i8*, i8** %param_state_434
  %slice_get_624 = call i64 @__omni_slice_get(i8* %col_ptr_623, i64 0)
  %t_625 = add i64 %slice_get_624, 1
  call void @__omni_slice_set(i8* %col_load_622, i64 0, i64 %t_625)
  br label %if_merge_42

if_merge_42:
  %t64_626 = load i64, i64* %var_is_cap_457
  %cond_627 = icmp eq i64 %t64_626, 1
  br i1 %cond_627, label %if_then_43, label %if_merge_43

if_then_43:
  %slice_ptr_628 = load i8*, i8** %param_code_440
  %p2i64_629 = ptrtoint i8* %slice_ptr_628 to i64
  %t64_630 = load i64, i64* %var_g_587
  %t_631 = mul i64 %t64_630, 2
  %t_632 = add i64 %t_631, 1
  %fn_ret_633 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_629, i64 9, i64 %t_632, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_43

if_merge_43:
  ret i64 1
if_merge_27:
  %t64_634 = load i64, i64* %var_c_450
  %cond_635 = icmp eq i64 %t64_634, 91
  br i1 %cond_635, label %if_then_44, label %if_merge_44

if_then_44:
  %col_load_636 = load i8*, i8** %param_state_434
  %col_ptr_637 = load i8*, i8** %param_state_434
  %slice_get_638 = call i64 @__omni_slice_get(i8* %col_ptr_637, i64 0)
  %t_639 = add i64 %slice_get_638, 1
  call void @__omni_slice_set(i8* %col_load_636, i64 0, i64 %t_639)
  %ptr_ld_640 = load i8*, i8** %param_pat_429
  %p2i64_641 = ptrtoint i8* %ptr_ld_640 to i64
  %t64_642 = load i64, i64* %param_plen_431
  %slice_ptr_643 = load i8*, i8** %param_state_434
  %p2i64_644 = ptrtoint i8* %slice_ptr_643 to i64
  %slice_ptr_645 = load i8*, i8** %param_cls_data_437
  %p2i64_646 = ptrtoint i8* %slice_ptr_645 to i64
  %slice_ptr_647 = load i8*, i8** %param_code_440
  %p2i64_648 = ptrtoint i8* %slice_ptr_647 to i64
  %fn_ret_649 = call i64 @__omni_re_impl_re_parse_char_class(i64 %p2i64_641, i64 %t64_642, i64 %p2i64_644, i64 %p2i64_646, i64 %p2i64_648, i64 -581005069656919554)
  ret i64 1
if_merge_44:
  %t64_650 = load i64, i64* %var_c_450
  %cond_651 = icmp eq i64 %t64_650, 94
  br i1 %cond_651, label %if_then_45, label %if_merge_45

if_then_45:
  %col_load_652 = load i8*, i8** %param_state_434
  %col_ptr_653 = load i8*, i8** %param_state_434
  %slice_get_654 = call i64 @__omni_slice_get(i8* %col_ptr_653, i64 0)
  %t_655 = add i64 %slice_get_654, 1
  call void @__omni_slice_set(i8* %col_load_652, i64 0, i64 %t_655)
  %slice_ptr_656 = load i8*, i8** %param_code_440
  %p2i64_657 = ptrtoint i8* %slice_ptr_656 to i64
  %fn_ret_658 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_657, i64 5, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_45:
  %t64_659 = load i64, i64* %var_c_450
  %cond_660 = icmp eq i64 %t64_659, 36
  br i1 %cond_660, label %if_then_46, label %if_merge_46

if_then_46:
  %col_load_661 = load i8*, i8** %param_state_434
  %col_ptr_662 = load i8*, i8** %param_state_434
  %slice_get_663 = call i64 @__omni_slice_get(i8* %col_ptr_662, i64 0)
  %t_664 = add i64 %slice_get_663, 1
  call void @__omni_slice_set(i8* %col_load_661, i64 0, i64 %t_664)
  %slice_ptr_665 = load i8*, i8** %param_code_440
  %p2i64_666 = ptrtoint i8* %slice_ptr_665 to i64
  %fn_ret_667 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_666, i64 6, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_46:
  %t64_668 = load i64, i64* %var_c_450
  %cond_669 = icmp eq i64 %t64_668, 46
  br i1 %cond_669, label %if_then_47, label %if_merge_47

if_then_47:
  %col_load_670 = load i8*, i8** %param_state_434
  %col_ptr_671 = load i8*, i8** %param_state_434
  %slice_get_672 = call i64 @__omni_slice_get(i8* %col_ptr_671, i64 0)
  %t_673 = add i64 %slice_get_672, 1
  call void @__omni_slice_set(i8* %col_load_670, i64 0, i64 %t_673)
  %slice_ptr_674 = load i8*, i8** %param_code_440
  %p2i64_675 = ptrtoint i8* %slice_ptr_674 to i64
  %fn_ret_676 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_675, i64 2, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_47:
  %t64_677 = load i64, i64* %var_c_450
  %cond_678 = icmp eq i64 %t64_677, 92
  br i1 %cond_678, label %if_then_48, label %if_merge_48

if_then_48:
  %col_load_679 = load i8*, i8** %param_state_434
  %col_ptr_680 = load i8*, i8** %param_state_434
  %slice_get_681 = call i64 @__omni_slice_get(i8* %col_ptr_680, i64 0)
  %t_682 = add i64 %slice_get_681, 1
  call void @__omni_slice_set(i8* %col_load_679, i64 0, i64 %t_682)
  %col_ptr_683 = load i8*, i8** %param_state_434
  %slice_get_684 = call i64 @__omni_slice_get(i8* %col_ptr_683, i64 0)
  %t64_685 = load i64, i64* %param_plen_431
  %cond_686 = icmp sge i64 %slice_get_684, %t64_685
  br i1 %cond_686, label %if_then_49, label %if_merge_49

if_then_49:
  %slice_ptr_687 = load i8*, i8** %param_code_440
  %p2i64_688 = ptrtoint i8* %slice_ptr_687 to i64
  %fn_ret_689 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_688, i64 1, i64 92, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_49:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_690 = load i8*, i8** %param_pat_429
  %p2i64_691 = ptrtoint i8* %ptr_ld_690 to i64
  %col_ptr_692 = load i8*, i8** %param_state_434
  %slice_get_693 = call i64 @__omni_slice_get(i8* %col_ptr_692, i64 0)
  %fn_ret_694 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_691, i64 %slice_get_693, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_694, i64* %var_nc_695
  %t64_698 = load i64, i64* %var_nc_695
  %cond_699 = icmp eq i64 %t64_698, 100
  br i1 %cond_699, label %sc_or_short_697, label %sc_or_rhs_697

sc_or_short_697:
  br label %sc_or_merge_697

sc_or_rhs_697:
  %t64_700 = load i64, i64* %var_nc_695
  %cond_701 = icmp eq i64 %t64_700, 119
  br label %sc_or_done_697

sc_or_done_697:
  br label %sc_or_merge_697

sc_or_merge_697:
  %or_cond_702 = phi i1 [ true, %sc_or_short_697 ], [ %cond_701, %sc_or_done_697 ]
  br i1 %or_cond_702, label %sc_or_short_696, label %sc_or_rhs_696

sc_or_short_696:
  br label %sc_or_merge_696

sc_or_rhs_696:
  %t64_703 = load i64, i64* %var_nc_695
  %cond_704 = icmp eq i64 %t64_703, 115
  br label %sc_or_done_696

sc_or_done_696:
  br label %sc_or_merge_696

sc_or_merge_696:
  %or_cond_705 = phi i1 [ true, %sc_or_short_696 ], [ %cond_704, %sc_or_done_696 ]
  br i1 %or_cond_705, label %if_then_50, label %if_merge_50

if_then_50:
  %col_load_706 = load i8*, i8** %param_state_434
  %col_ptr_707 = load i8*, i8** %param_state_434
  %slice_get_708 = call i64 @__omni_slice_get(i8* %col_ptr_707, i64 0)
  %t_709 = add i64 %slice_get_708, 1
  call void @__omni_slice_set(i8* %col_load_706, i64 0, i64 %t_709)
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_710 = load i8*, i8** %param_cls_data_437
  %len_res_711 = call i64 @__omni_slice_len(i8* %col_ptr_710)
  store i64 %len_res_711, i64* %var_c_off_712
  %slice_load_713 = load i8*, i8** %param_cls_data_437
  call void @__omni_slice_append_typed(i8* %slice_load_713, i64 0, i64 0)
  %slice_ptr_714 = load i8*, i8** %param_cls_data_437
  %p2i64_715 = ptrtoint i8* %slice_ptr_714 to i64
  %t64_716 = load i64, i64* %var_c_off_712
  %t64_717 = load i64, i64* %var_nc_695
  %fn_ret_718 = call i64 @__omni_re_impl_re_add_escape_class(i64 %p2i64_715, i64 %t64_716, i64 %t64_717, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_719 = load i8*, i8** %param_code_440
  %p2i64_720 = ptrtoint i8* %slice_ptr_719 to i64
  %t64_721 = load i64, i64* %var_c_off_712
  %fn_ret_722 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_720, i64 3, i64 %t64_721, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_50:
  %t64_725 = load i64, i64* %var_nc_695
  %cond_726 = icmp eq i64 %t64_725, 68
  br i1 %cond_726, label %sc_or_short_724, label %sc_or_rhs_724

sc_or_short_724:
  br label %sc_or_merge_724

sc_or_rhs_724:
  %t64_727 = load i64, i64* %var_nc_695
  %cond_728 = icmp eq i64 %t64_727, 87
  br label %sc_or_done_724

sc_or_done_724:
  br label %sc_or_merge_724

sc_or_merge_724:
  %or_cond_729 = phi i1 [ true, %sc_or_short_724 ], [ %cond_728, %sc_or_done_724 ]
  br i1 %or_cond_729, label %sc_or_short_723, label %sc_or_rhs_723

sc_or_short_723:
  br label %sc_or_merge_723

sc_or_rhs_723:
  %t64_730 = load i64, i64* %var_nc_695
  %cond_731 = icmp eq i64 %t64_730, 83
  br label %sc_or_done_723

sc_or_done_723:
  br label %sc_or_merge_723

sc_or_merge_723:
  %or_cond_732 = phi i1 [ true, %sc_or_short_723 ], [ %cond_731, %sc_or_done_723 ]
  br i1 %or_cond_732, label %if_then_51, label %if_merge_51

if_then_51:
  %col_load_733 = load i8*, i8** %param_state_434
  %col_ptr_734 = load i8*, i8** %param_state_434
  %slice_get_735 = call i64 @__omni_slice_get(i8* %col_ptr_734, i64 0)
  %t_736 = add i64 %slice_get_735, 1
  call void @__omni_slice_set(i8* %col_load_733, i64 0, i64 %t_736)
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_737 = load i8*, i8** %param_cls_data_437
  %len_res_738 = call i64 @__omni_slice_len(i8* %col_ptr_737)
  store i64 %len_res_738, i64* %var_c_off_739
  %slice_load_740 = load i8*, i8** %param_cls_data_437
  call void @__omni_slice_append_typed(i8* %slice_load_740, i64 0, i64 0)
  %slice_ptr_741 = load i8*, i8** %param_cls_data_437
  %p2i64_742 = ptrtoint i8* %slice_ptr_741 to i64
  %t64_743 = load i64, i64* %var_c_off_739
  %t64_744 = load i64, i64* %var_nc_695
  %t_745 = add i64 %t64_744, 32
  %fn_ret_746 = call i64 @__omni_re_impl_re_add_escape_class(i64 %p2i64_742, i64 %t64_743, i64 %t_745, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_747 = load i8*, i8** %param_code_440
  %p2i64_748 = ptrtoint i8* %slice_ptr_747 to i64
  %t64_749 = load i64, i64* %var_c_off_739
  %fn_ret_750 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_748, i64 4, i64 %t64_749, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_51:
  %t64_751 = load i64, i64* %var_nc_695
  %cond_752 = icmp eq i64 %t64_751, 98
  br i1 %cond_752, label %if_then_52, label %if_merge_52

if_then_52:
  %col_load_753 = load i8*, i8** %param_state_434
  %col_ptr_754 = load i8*, i8** %param_state_434
  %slice_get_755 = call i64 @__omni_slice_get(i8* %col_ptr_754, i64 0)
  %t_756 = add i64 %slice_get_755, 1
  call void @__omni_slice_set(i8* %col_load_753, i64 0, i64 %t_756)
  %slice_ptr_757 = load i8*, i8** %param_code_440
  %p2i64_758 = ptrtoint i8* %slice_ptr_757 to i64
  %fn_ret_759 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_758, i64 11, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_52:
  %t64_760 = load i64, i64* %var_nc_695
  %cond_761 = icmp eq i64 %t64_760, 66
  br i1 %cond_761, label %if_then_53, label %if_merge_53

if_then_53:
  %col_load_762 = load i8*, i8** %param_state_434
  %col_ptr_763 = load i8*, i8** %param_state_434
  %slice_get_764 = call i64 @__omni_slice_get(i8* %col_ptr_763, i64 0)
  %t_765 = add i64 %slice_get_764, 1
  call void @__omni_slice_set(i8* %col_load_762, i64 0, i64 %t_765)
  %slice_ptr_766 = load i8*, i8** %param_code_440
  %p2i64_767 = ptrtoint i8* %slice_ptr_766 to i64
  %fn_ret_768 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_767, i64 11, i64 1, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_53:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_769 = load i8*, i8** %param_pat_429
  %p2i64_770 = ptrtoint i8* %ptr_ld_769 to i64
  %t64_771 = load i64, i64* %param_plen_431
  %slice_ptr_772 = load i8*, i8** %param_state_434
  %p2i64_773 = ptrtoint i8* %slice_ptr_772 to i64
  %fn_ret_774 = call i64 @__omni_re_impl_re_unescape_byte(i64 %p2i64_770, i64 %t64_771, i64 %p2i64_773, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_774, i64* %var_b_775
  %slice_ptr_776 = load i8*, i8** %param_code_440
  %p2i64_777 = ptrtoint i8* %slice_ptr_776 to i64
  %t64_778 = load i64, i64* %var_b_775
  %fn_ret_779 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_777, i64 1, i64 %t64_778, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
if_merge_48:
  %col_load_780 = load i8*, i8** %param_state_434
  %col_ptr_781 = load i8*, i8** %param_state_434
  %slice_get_782 = call i64 @__omni_slice_get(i8* %col_ptr_781, i64 0)
  %t_783 = add i64 %slice_get_782, 1
  call void @__omni_slice_set(i8* %col_load_780, i64 0, i64 %t_783)
  %slice_ptr_784 = load i8*, i8** %param_code_440
  %p2i64_785 = ptrtoint i8* %slice_ptr_784 to i64
  %t64_786 = load i64, i64* %var_c_450
  %fn_ret_787 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_785, i64 1, i64 %t64_786, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 1
}

define i64 @__omni_re_impl_re_parse_uint(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_pat_790 = alloca i8*
  %param_plen_792 = alloca i64
  %param_state_795 = alloca i8*
  %var_val_796 = alloca i64
  %var_any_797 = alloca i64
  %var_c_807 = alloca i64
  %padd_res_p_818 = alloca i64
  %padd_idx_p_818 = alloca i64
  store i8* null, i8** %param_pat_790
  store i8* null, i8** %param_state_795
  %param_unset_pat_788 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_pat_788 = select i1 %param_unset_pat_788, i64 0, i64 %arg0
  %param_strp_pat_789 = inttoptr i64 %param_dsel_pat_788 to i8*
  store i8* %param_strp_pat_789, i8** %param_pat_790
  %param_unset_plen_791 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_plen_791 = select i1 %param_unset_plen_791, i64 0, i64 %arg1
  store i64 %param_dsel_plen_791, i64* %param_plen_792
  %param_unset_state_793 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_state_793 = select i1 %param_unset_state_793, i64 0, i64 %arg2
  %ptr_cast_state_794 = inttoptr i64 %param_dsel_state_793 to i8*
  store i8* %ptr_cast_state_794, i8** %param_state_795
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_val_796
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_any_797
  br label %while_cond_54

while_cond_54:
  %col_ptr_798 = load i8*, i8** %param_state_795
  %slice_get_799 = call i64 @__omni_slice_get(i8* %col_ptr_798, i64 0)
  %t64_800 = load i64, i64* %param_plen_792
  %cond_801 = icmp slt i64 %slice_get_799, %t64_800
  br i1 %cond_801, label %while_body_54, label %while_exit_54

while_body_54:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_802 = load i8*, i8** %param_pat_790
  %p2i64_803 = ptrtoint i8* %ptr_ld_802 to i64
  %col_ptr_804 = load i8*, i8** %param_state_795
  %slice_get_805 = call i64 @__omni_slice_get(i8* %col_ptr_804, i64 0)
  %fn_ret_806 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_803, i64 %slice_get_805, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_806, i64* %var_c_807
  %t64_809 = load i64, i64* %var_c_807
  %cond_810 = icmp sge i64 %t64_809, 48
  br i1 %cond_810, label %sc_and_rhs_808, label %sc_and_short_808

sc_and_short_808:
  br label %sc_and_merge_808

sc_and_rhs_808:
  %t64_811 = load i64, i64* %var_c_807
  %cond_812 = icmp sle i64 %t64_811, 57
  br label %sc_and_done_808

sc_and_done_808:
  br label %sc_and_merge_808

sc_and_merge_808:
  %and_cond_813 = phi i1 [ false, %sc_and_short_808 ], [ %cond_812, %sc_and_done_808 ]
  br i1 %and_cond_813, label %if_then_55, label %if_else_55

if_then_55:
  call void @__omni_c_return_ptr(i8* null)
  %t64_814 = load i64, i64* %var_val_796
  %t_815 = mul i64 %t64_814, 10
  %t64_816 = load i64, i64* %var_c_807
  %t_817 = sub i64 %t64_816, 48
  %padd_lp_818 = inttoptr i64 %t_815 to i8*
  %padd_rp_818 = inttoptr i64 %t_817 to i8*
  %padd_lk_818 = call i64 @__omni_ptr_kind(i8* %padd_lp_818)
  %padd_rk_818 = call i64 @__omni_ptr_kind(i8* %padd_rp_818)
  %padd_sll_818 = icmp eq i64 %padd_lk_818, 1
  %padd_slr_818 = icmp eq i64 %padd_rk_818, 1
  %padd_bsl_818 = and i1 %padd_sll_818, %padd_slr_818
  br i1 %padd_bsl_818, label %padd_sl_818, label %padd_chk_st_818

padd_sl_818:
  %padd_ll_818 = call i64 @__omni_slice_len(i8* %padd_lp_818)
  %padd_rl_818 = call i64 @__omni_slice_len(i8* %padd_rp_818)
  %padd_tl_818 = add i64 %padd_ll_818, %padd_rl_818
  %padd_cap_818 = add i64 %padd_tl_818, 4
  %padd_out_sl_818 = call i8* @__omni_slice_create(i64 %padd_cap_818)
  store i64 0, i64* %padd_idx_p_818
  br label %padd_sl_l1_818

padd_sl_l1_818:
  %padd_i1_818 = load i64, i64* %padd_idx_p_818
  %padd_c1_818 = icmp slt i64 %padd_i1_818, %padd_ll_818
  br i1 %padd_c1_818, label %padd_sl_b1_818, label %padd_sl_l2_init_818

padd_sl_b1_818:
  %padd_e1_818 = call i64 @__omni_slice_get(i8* %padd_lp_818, i64 %padd_i1_818)
  call void @__omni_slice_append(i8* %padd_out_sl_818, i64 %padd_e1_818)
  %padd_n1_818 = add i64 %padd_i1_818, 1
  store i64 %padd_n1_818, i64* %padd_idx_p_818
  br label %padd_sl_l1_818

padd_sl_l2_init_818:
  store i64 0, i64* %padd_idx_p_818
  br label %padd_sl_l2_818

padd_sl_l2_818:
  %padd_i2_818 = load i64, i64* %padd_idx_p_818
  %padd_c2_818 = icmp slt i64 %padd_i2_818, %padd_rl_818
  br i1 %padd_c2_818, label %padd_sl_b2_818, label %padd_sl_end_818

padd_sl_b2_818:
  %padd_e2_818 = call i64 @__omni_slice_get(i8* %padd_rp_818, i64 %padd_i2_818)
  call void @__omni_slice_append(i8* %padd_out_sl_818, i64 %padd_e2_818)
  %padd_n2_818 = add i64 %padd_i2_818, 1
  store i64 %padd_n2_818, i64* %padd_idx_p_818
  br label %padd_sl_l2_818

padd_sl_end_818:
  call void @__omni_c_return_ptr(i8* %padd_out_sl_818)
  %padd_sl64_818 = ptrtoint i8* %padd_out_sl_818 to i64
  store i64 %padd_sl64_818, i64* %padd_res_p_818
  br label %padd_done_818

padd_chk_st_818:
  %padd_stl_818 = icmp eq i64 %padd_lk_818, 6
  %padd_str_818 = icmp eq i64 %padd_rk_818, 6
  %padd_bst_818 = and i1 %padd_stl_818, %padd_str_818
  br i1 %padd_bst_818, label %padd_st_818, label %padd_int_818

padd_st_818:
  %padd_sc_818 = call i8* @__omni_str_concat(i8* %padd_lp_818, i8* %padd_rp_818)
  call void @__omni_c_return_ptr(i8* %padd_sc_818)
  %padd_st64_818 = ptrtoint i8* %padd_sc_818 to i64
  store i64 %padd_st64_818, i64* %padd_res_p_818
  br label %padd_done_818

padd_int_818:
  %padd_iv_818 = add i64 %t_815, %t_817
  store i64 %padd_iv_818, i64* %padd_res_p_818
  br label %padd_done_818

padd_done_818:
  %padd_out_818 = load i64, i64* %padd_res_p_818
  store i64 %padd_out_818, i64* %var_val_796
  %col_load_819 = load i8*, i8** %param_state_795
  %col_ptr_820 = load i8*, i8** %param_state_795
  %slice_get_821 = call i64 @__omni_slice_get(i8* %col_ptr_820, i64 0)
  %t_822 = add i64 %slice_get_821, 1
  call void @__omni_slice_set(i8* %col_load_819, i64 0, i64 %t_822)
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_any_797
  br label %if_merge_55

if_else_55:
  br label %while_exit_54
if_merge_55:
  br label %while_cond_54

while_exit_54:
  %t64_823 = load i64, i64* %var_any_797
  %cond_824 = icmp eq i64 %t64_823, 0
  br i1 %cond_824, label %if_then_56, label %if_merge_56

if_then_56:
  ret i64 -1
if_merge_56:
  %t64_825 = load i64, i64* %var_val_796
  ret i64 %t64_825
}

define i64 @__omni_re_impl_re_shift_code_from(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_code_828 = alloca i8*
  %param_start_pc_830 = alloca i64
  %var_n_words_833 = alloca i64
  %var_start_w_836 = alloca i64
  %var_wi_842 = alloca i64
  %var_end_pc_858 = alloca i64
  %var_adj_pc_861 = alloca i64
  %var_op_869 = alloca i64
  store i8* null, i8** %param_code_828
  %param_unset_code_826 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_code_826 = select i1 %param_unset_code_826, i64 0, i64 %arg0
  %ptr_cast_code_827 = inttoptr i64 %param_dsel_code_826 to i8*
  store i8* %ptr_cast_code_827, i8** %param_code_828
  %param_unset_start_pc_829 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_start_pc_829 = select i1 %param_unset_start_pc_829, i64 0, i64 %arg1
  store i64 %param_dsel_start_pc_829, i64* %param_start_pc_830
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_831 = load i8*, i8** %param_code_828
  %len_res_832 = call i64 @__omni_slice_len(i8* %col_ptr_831)
  store i64 %len_res_832, i64* %var_n_words_833
  call void @__omni_c_return_ptr(i8* null)
  %t64_834 = load i64, i64* %param_start_pc_830
  %t_835 = mul i64 %t64_834, 3
  store i64 %t_835, i64* %var_start_w_836
  %slice_load_837 = load i8*, i8** %param_code_828
  call void @__omni_slice_append_typed(i8* %slice_load_837, i64 0, i64 0)
  %slice_load_838 = load i8*, i8** %param_code_828
  call void @__omni_slice_append_typed(i8* %slice_load_838, i64 0, i64 0)
  %slice_load_839 = load i8*, i8** %param_code_828
  call void @__omni_slice_append_typed(i8* %slice_load_839, i64 0, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_840 = load i64, i64* %var_n_words_833
  %t_841 = sub i64 %t64_840, 1
  store i64 %t_841, i64* %var_wi_842
  br label %while_cond_57

while_cond_57:
  %t64_843 = load i64, i64* %var_wi_842
  %t64_844 = load i64, i64* %var_start_w_836
  %cond_845 = icmp sge i64 %t64_843, %t64_844
  br i1 %cond_845, label %while_body_57, label %while_exit_57

while_body_57:
  %col_load_846 = load i8*, i8** %param_code_828
  %col_ptr_847 = load i8*, i8** %param_code_828
  %t64_848 = load i64, i64* %var_wi_842
  %slice_get_849 = call i64 @__omni_slice_get(i8* %col_ptr_847, i64 %t64_848)
  %t64_850 = load i64, i64* %var_wi_842
  %t_851 = add i64 %t64_850, 3
  call void @__omni_slice_set(i8* %col_load_846, i64 %t_851, i64 %slice_get_849)
  call void @__omni_c_return_ptr(i8* null)
  %t64_852 = load i64, i64* %var_wi_842
  %t_853 = sub i64 %t64_852, 1
  store i64 %t_853, i64* %var_wi_842
  br label %while_cond_57

while_exit_57:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_854 = load i8*, i8** %param_code_828
  %len_res_855 = call i64 @__omni_slice_len(i8* %col_ptr_854)
  %div_zero_857 = icmp eq i64 3, 0
  br i1 %div_zero_857, label %div_throw_857, label %div_ok_857

div_throw_857:
  %zde_ty_857 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_857 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_857, i8* %zde_msg_857)
  unreachable

div_ok_857:
  %div_res_857 = sdiv i64 %len_res_855, 3
  store i64 %div_res_857, i64* %var_end_pc_858
  call void @__omni_c_return_ptr(i8* null)
  %t64_859 = load i64, i64* %param_start_pc_830
  %t_860 = add i64 %t64_859, 1
  store i64 %t_860, i64* %var_adj_pc_861
  br label %while_cond_58

while_cond_58:
  %t64_862 = load i64, i64* %var_adj_pc_861
  %t64_863 = load i64, i64* %var_end_pc_858
  %cond_864 = icmp slt i64 %t64_862, %t64_863
  br i1 %cond_864, label %while_body_58, label %while_exit_58

while_body_58:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_865 = load i8*, i8** %param_code_828
  %t64_866 = load i64, i64* %var_adj_pc_861
  %t_867 = mul i64 %t64_866, 3
  %slice_get_868 = call i64 @__omni_slice_get(i8* %col_ptr_865, i64 %t_867)
  store i64 %slice_get_868, i64* %var_op_869
  %t64_870 = load i64, i64* %var_op_869
  %cond_871 = icmp eq i64 %t64_870, 7
  br i1 %cond_871, label %if_then_59, label %if_merge_59

if_then_59:
  %col_ptr_872 = load i8*, i8** %param_code_828
  %t64_873 = load i64, i64* %var_adj_pc_861
  %t_874 = mul i64 %t64_873, 3
  %t_875 = add i64 %t_874, 1
  %slice_get_876 = call i64 @__omni_slice_get(i8* %col_ptr_872, i64 %t_875)
  %t64_877 = load i64, i64* %param_start_pc_830
  %cond_878 = icmp sge i64 %slice_get_876, %t64_877
  br i1 %cond_878, label %if_then_60, label %if_merge_60

if_then_60:
  %col_load_879 = load i8*, i8** %param_code_828
  %col_ptr_880 = load i8*, i8** %param_code_828
  %t64_881 = load i64, i64* %var_adj_pc_861
  %t_882 = mul i64 %t64_881, 3
  %t_883 = add i64 %t_882, 1
  %slice_get_884 = call i64 @__omni_slice_get(i8* %col_ptr_880, i64 %t_883)
  %t_885 = add i64 %slice_get_884, 1
  %t64_886 = load i64, i64* %var_adj_pc_861
  %t_887 = mul i64 %t64_886, 3
  %t_888 = add i64 %t_887, 1
  call void @__omni_slice_set(i8* %col_load_879, i64 %t_888, i64 %t_885)
  br label %if_merge_60

if_merge_60:
  br label %if_merge_59

if_merge_59:
  %t64_889 = load i64, i64* %var_op_869
  %cond_890 = icmp eq i64 %t64_889, 8
  br i1 %cond_890, label %if_then_61, label %if_merge_61

if_then_61:
  %col_ptr_891 = load i8*, i8** %param_code_828
  %t64_892 = load i64, i64* %var_adj_pc_861
  %t_893 = mul i64 %t64_892, 3
  %t_894 = add i64 %t_893, 1
  %slice_get_895 = call i64 @__omni_slice_get(i8* %col_ptr_891, i64 %t_894)
  %t64_896 = load i64, i64* %param_start_pc_830
  %cond_897 = icmp sge i64 %slice_get_895, %t64_896
  br i1 %cond_897, label %if_then_62, label %if_merge_62

if_then_62:
  %col_load_898 = load i8*, i8** %param_code_828
  %col_ptr_899 = load i8*, i8** %param_code_828
  %t64_900 = load i64, i64* %var_adj_pc_861
  %t_901 = mul i64 %t64_900, 3
  %t_902 = add i64 %t_901, 1
  %slice_get_903 = call i64 @__omni_slice_get(i8* %col_ptr_899, i64 %t_902)
  %t_904 = add i64 %slice_get_903, 1
  %t64_905 = load i64, i64* %var_adj_pc_861
  %t_906 = mul i64 %t64_905, 3
  %t_907 = add i64 %t_906, 1
  call void @__omni_slice_set(i8* %col_load_898, i64 %t_907, i64 %t_904)
  br label %if_merge_62

if_merge_62:
  %col_ptr_908 = load i8*, i8** %param_code_828
  %t64_909 = load i64, i64* %var_adj_pc_861
  %t_910 = mul i64 %t64_909, 3
  %t_911 = add i64 %t_910, 2
  %slice_get_912 = call i64 @__omni_slice_get(i8* %col_ptr_908, i64 %t_911)
  %t64_913 = load i64, i64* %param_start_pc_830
  %cond_914 = icmp sge i64 %slice_get_912, %t64_913
  br i1 %cond_914, label %if_then_63, label %if_merge_63

if_then_63:
  %col_load_915 = load i8*, i8** %param_code_828
  %col_ptr_916 = load i8*, i8** %param_code_828
  %t64_917 = load i64, i64* %var_adj_pc_861
  %t_918 = mul i64 %t64_917, 3
  %t_919 = add i64 %t_918, 2
  %slice_get_920 = call i64 @__omni_slice_get(i8* %col_ptr_916, i64 %t_919)
  %t_921 = add i64 %slice_get_920, 1
  %t64_922 = load i64, i64* %var_adj_pc_861
  %t_923 = mul i64 %t64_922, 3
  %t_924 = add i64 %t_923, 2
  call void @__omni_slice_set(i8* %col_load_915, i64 %t_924, i64 %t_921)
  br label %if_merge_63

if_merge_63:
  br label %if_merge_61

if_merge_61:
  call void @__omni_c_return_ptr(i8* null)
  %t64_925 = load i64, i64* %var_adj_pc_861
  %t_926 = add i64 %t64_925, 1
  store i64 %t_926, i64* %var_adj_pc_861
  br label %while_cond_58

while_exit_58:
  ret i64 0
}

define i64 @__omni_re_impl_re_parse_repeat(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_pat_929 = alloca i8*
  %param_plen_931 = alloca i64
  %param_state_934 = alloca i8*
  %param_cls_data_937 = alloca i8*
  %param_code_940 = alloca i8*
  %var_atom_src_start_943 = alloca i64
  %var_saved_group_cnt_946 = alloca i64
  %var_pc_before_951 = alloca i64
  %var_ok_962 = alloca i64
  %var_atom_src_end_967 = alloca i64
  %var_q_977 = alloca i64
  %var_lazy_992 = alloca i64
  %var_sp_1014 = alloca i64
  %var_after_1019 = alloca i64
  %var_body_start_w_1048 = alloca i64
  %var_after_1059 = alloca i64
  %var_save_pos_1086 = alloca i64
  %var_min_r_1097 = alloca i64
  %var_max_r_1107 = alloca i64
  %var_lazy_1152 = alloca i64
  %var_after_q_pos_1171 = alloca i64
  %dynm_res_1180 = alloca i64
  %var_k_1184 = alloca i64
  %var_loop_sp_1207 = alloca i64
  %var_body_pc_1212 = alloca i64
  %var_after_pc_1233 = alloca i64
  %var_opt_cnt_1259 = alloca i64
  %slice_var_opt_splits_1260 = alloca i8*
  %var_oi_1262 = alloca i64
  %var_sp_1269 = alloca i64
  %var_body_pc_1274 = alloca i64
  %var_end_pc_1297 = alloca i64
  %var_pi_1298 = alloca i64
  %var_sp_1306 = alloca i64
  %var_bpc_1311 = alloca i64
  store i8* null, i8** %param_pat_929
  store i8* null, i8** %param_state_934
  store i8* null, i8** %param_cls_data_937
  store i8* null, i8** %param_code_940
  store i8* null, i8** %slice_var_opt_splits_1260
  %param_unset_pat_927 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_pat_927 = select i1 %param_unset_pat_927, i64 0, i64 %arg0
  %param_strp_pat_928 = inttoptr i64 %param_dsel_pat_927 to i8*
  store i8* %param_strp_pat_928, i8** %param_pat_929
  %param_unset_plen_930 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_plen_930 = select i1 %param_unset_plen_930, i64 0, i64 %arg1
  store i64 %param_dsel_plen_930, i64* %param_plen_931
  %param_unset_state_932 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_state_932 = select i1 %param_unset_state_932, i64 0, i64 %arg2
  %ptr_cast_state_933 = inttoptr i64 %param_dsel_state_932 to i8*
  store i8* %ptr_cast_state_933, i8** %param_state_934
  %param_unset_cls_data_935 = icmp eq i64 %arg3, -581005069656919554
  %param_dsel_cls_data_935 = select i1 %param_unset_cls_data_935, i64 0, i64 %arg3
  %ptr_cast_cls_data_936 = inttoptr i64 %param_dsel_cls_data_935 to i8*
  store i8* %ptr_cast_cls_data_936, i8** %param_cls_data_937
  %param_unset_code_938 = icmp eq i64 %arg4, -581005069656919554
  %param_dsel_code_938 = select i1 %param_unset_code_938, i64 0, i64 %arg4
  %ptr_cast_code_939 = inttoptr i64 %param_dsel_code_938 to i8*
  store i8* %ptr_cast_code_939, i8** %param_code_940
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_941 = load i8*, i8** %param_state_934
  %slice_get_942 = call i64 @__omni_slice_get(i8* %col_ptr_941, i64 0)
  store i64 %slice_get_942, i64* %var_atom_src_start_943
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_944 = load i8*, i8** %param_state_934
  %slice_get_945 = call i64 @__omni_slice_get(i8* %col_ptr_944, i64 1)
  store i64 %slice_get_945, i64* %var_saved_group_cnt_946
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_947 = load i8*, i8** %param_code_940
  %len_res_948 = call i64 @__omni_slice_len(i8* %col_ptr_947)
  %div_zero_950 = icmp eq i64 3, 0
  br i1 %div_zero_950, label %div_throw_950, label %div_ok_950

div_throw_950:
  %zde_ty_950 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_950 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_950, i8* %zde_msg_950)
  unreachable

div_ok_950:
  %div_res_950 = sdiv i64 %len_res_948, 3
  store i64 %div_res_950, i64* %var_pc_before_951
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_952 = load i8*, i8** %param_pat_929
  %p2i64_953 = ptrtoint i8* %ptr_ld_952 to i64
  %t64_954 = load i64, i64* %param_plen_931
  %slice_ptr_955 = load i8*, i8** %param_state_934
  %p2i64_956 = ptrtoint i8* %slice_ptr_955 to i64
  %slice_ptr_957 = load i8*, i8** %param_cls_data_937
  %p2i64_958 = ptrtoint i8* %slice_ptr_957 to i64
  %slice_ptr_959 = load i8*, i8** %param_code_940
  %p2i64_960 = ptrtoint i8* %slice_ptr_959 to i64
  %fn_ret_961 = call i64 @__omni_re_impl_re_parse_atom(i64 %p2i64_953, i64 %t64_954, i64 %p2i64_956, i64 %p2i64_958, i64 %p2i64_960, i64 -581005069656919554)
  store i64 %fn_ret_961, i64* %var_ok_962
  %t64_963 = load i64, i64* %var_ok_962
  %cond_964 = icmp eq i64 %t64_963, 0
  br i1 %cond_964, label %if_then_64, label %if_merge_64

if_then_64:
  ret i64 0
if_merge_64:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_965 = load i8*, i8** %param_state_934
  %slice_get_966 = call i64 @__omni_slice_get(i8* %col_ptr_965, i64 0)
  store i64 %slice_get_966, i64* %var_atom_src_end_967
  %col_ptr_968 = load i8*, i8** %param_state_934
  %slice_get_969 = call i64 @__omni_slice_get(i8* %col_ptr_968, i64 0)
  %t64_970 = load i64, i64* %param_plen_931
  %cond_971 = icmp sge i64 %slice_get_969, %t64_970
  br i1 %cond_971, label %if_then_65, label %if_merge_65

if_then_65:
  ret i64 1
if_merge_65:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_972 = load i8*, i8** %param_pat_929
  %p2i64_973 = ptrtoint i8* %ptr_ld_972 to i64
  %col_ptr_974 = load i8*, i8** %param_state_934
  %slice_get_975 = call i64 @__omni_slice_get(i8* %col_ptr_974, i64 0)
  %fn_ret_976 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_973, i64 %slice_get_975, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_976, i64* %var_q_977
  %t64_980 = load i64, i64* %var_q_977
  %cond_981 = icmp eq i64 %t64_980, 42
  br i1 %cond_981, label %sc_or_short_979, label %sc_or_rhs_979

sc_or_short_979:
  br label %sc_or_merge_979

sc_or_rhs_979:
  %t64_982 = load i64, i64* %var_q_977
  %cond_983 = icmp eq i64 %t64_982, 43
  br label %sc_or_done_979

sc_or_done_979:
  br label %sc_or_merge_979

sc_or_merge_979:
  %or_cond_984 = phi i1 [ true, %sc_or_short_979 ], [ %cond_983, %sc_or_done_979 ]
  br i1 %or_cond_984, label %sc_or_short_978, label %sc_or_rhs_978

sc_or_short_978:
  br label %sc_or_merge_978

sc_or_rhs_978:
  %t64_985 = load i64, i64* %var_q_977
  %cond_986 = icmp eq i64 %t64_985, 63
  br label %sc_or_done_978

sc_or_done_978:
  br label %sc_or_merge_978

sc_or_merge_978:
  %or_cond_987 = phi i1 [ true, %sc_or_short_978 ], [ %cond_986, %sc_or_done_978 ]
  br i1 %or_cond_987, label %if_then_66, label %if_merge_66

if_then_66:
  %col_load_988 = load i8*, i8** %param_state_934
  %col_ptr_989 = load i8*, i8** %param_state_934
  %slice_get_990 = call i64 @__omni_slice_get(i8* %col_ptr_989, i64 0)
  %t_991 = add i64 %slice_get_990, 1
  call void @__omni_slice_set(i8* %col_load_988, i64 0, i64 %t_991)
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_lazy_992
  %col_ptr_994 = load i8*, i8** %param_state_934
  %slice_get_995 = call i64 @__omni_slice_get(i8* %col_ptr_994, i64 0)
  %t64_996 = load i64, i64* %param_plen_931
  %cond_997 = icmp slt i64 %slice_get_995, %t64_996
  br i1 %cond_997, label %sc_and_rhs_993, label %sc_and_short_993

sc_and_short_993:
  br label %sc_and_merge_993

sc_and_rhs_993:
  %ptr_ld_998 = load i8*, i8** %param_pat_929
  %p2i64_999 = ptrtoint i8* %ptr_ld_998 to i64
  %col_ptr_1000 = load i8*, i8** %param_state_934
  %slice_get_1001 = call i64 @__omni_slice_get(i8* %col_ptr_1000, i64 0)
  %fn_ret_1002 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_999, i64 %slice_get_1001, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_1003 = icmp eq i64 %fn_ret_1002, 63
  br label %sc_and_done_993

sc_and_done_993:
  br label %sc_and_merge_993

sc_and_merge_993:
  %and_cond_1004 = phi i1 [ false, %sc_and_short_993 ], [ %cond_1003, %sc_and_done_993 ]
  br i1 %and_cond_1004, label %if_then_67, label %if_merge_67

if_then_67:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_lazy_992
  %col_load_1005 = load i8*, i8** %param_state_934
  %col_ptr_1006 = load i8*, i8** %param_state_934
  %slice_get_1007 = call i64 @__omni_slice_get(i8* %col_ptr_1006, i64 0)
  %t_1008 = add i64 %slice_get_1007, 1
  call void @__omni_slice_set(i8* %col_load_1005, i64 0, i64 %t_1008)
  br label %if_merge_67

if_merge_67:
  %t64_1009 = load i64, i64* %var_q_977
  %cond_1010 = icmp eq i64 %t64_1009, 43
  br i1 %cond_1010, label %if_then_68, label %if_merge_68

if_then_68:
  call void @__omni_c_return_ptr(i8* null)
  %slice_ptr_1011 = load i8*, i8** %param_code_940
  %p2i64_1012 = ptrtoint i8* %slice_ptr_1011 to i64
  %fn_ret_1013 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_1012, i64 8, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1013, i64* %var_sp_1014
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1015 = load i8*, i8** %param_code_940
  %len_res_1016 = call i64 @__omni_slice_len(i8* %col_ptr_1015)
  %div_zero_1018 = icmp eq i64 3, 0
  br i1 %div_zero_1018, label %div_throw_1018, label %div_ok_1018

div_throw_1018:
  %zde_ty_1018 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_1018 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_1018, i8* %zde_msg_1018)
  unreachable

div_ok_1018:
  %div_res_1018 = sdiv i64 %len_res_1016, 3
  store i64 %div_res_1018, i64* %var_after_1019
  %t64_1020 = load i64, i64* %var_lazy_992
  %cond_1021 = icmp eq i64 %t64_1020, 1
  br i1 %cond_1021, label %if_then_69, label %if_else_69

if_then_69:
  %slice_ptr_1022 = load i8*, i8** %param_code_940
  %p2i64_1023 = ptrtoint i8* %slice_ptr_1022 to i64
  %t64_1024 = load i64, i64* %var_sp_1014
  %t64_1025 = load i64, i64* %var_after_1019
  %fn_ret_1026 = call i64 @__omni_re_impl_re_patch_a1(i64 %p2i64_1023, i64 %t64_1024, i64 %t64_1025, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_1027 = load i8*, i8** %param_code_940
  %p2i64_1028 = ptrtoint i8* %slice_ptr_1027 to i64
  %t64_1029 = load i64, i64* %var_sp_1014
  %t64_1030 = load i64, i64* %var_pc_before_951
  %fn_ret_1031 = call i64 @__omni_re_impl_re_patch_a2(i64 %p2i64_1028, i64 %t64_1029, i64 %t64_1030, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_69

if_else_69:
  %slice_ptr_1032 = load i8*, i8** %param_code_940
  %p2i64_1033 = ptrtoint i8* %slice_ptr_1032 to i64
  %t64_1034 = load i64, i64* %var_sp_1014
  %t64_1035 = load i64, i64* %var_pc_before_951
  %fn_ret_1036 = call i64 @__omni_re_impl_re_patch_a1(i64 %p2i64_1033, i64 %t64_1034, i64 %t64_1035, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_1037 = load i8*, i8** %param_code_940
  %p2i64_1038 = ptrtoint i8* %slice_ptr_1037 to i64
  %t64_1039 = load i64, i64* %var_sp_1014
  %t64_1040 = load i64, i64* %var_after_1019
  %fn_ret_1041 = call i64 @__omni_re_impl_re_patch_a2(i64 %p2i64_1038, i64 %t64_1039, i64 %t64_1040, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_69

if_merge_69:
  ret i64 1
if_merge_68:
  %slice_ptr_1042 = load i8*, i8** %param_code_940
  %p2i64_1043 = ptrtoint i8* %slice_ptr_1042 to i64
  %t64_1044 = load i64, i64* %var_pc_before_951
  %fn_ret_1045 = call i64 @__omni_re_impl_re_shift_code_from(i64 %p2i64_1043, i64 %t64_1044, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  call void @__omni_c_return_ptr(i8* null)
  %t64_1046 = load i64, i64* %var_pc_before_951
  %t_1047 = mul i64 %t64_1046, 3
  store i64 %t_1047, i64* %var_body_start_w_1048
  %t64_1049 = load i64, i64* %var_q_977
  %cond_1050 = icmp eq i64 %t64_1049, 42
  br i1 %cond_1050, label %if_then_70, label %if_merge_70

if_then_70:
  %slice_ptr_1051 = load i8*, i8** %param_code_940
  %p2i64_1052 = ptrtoint i8* %slice_ptr_1051 to i64
  %t64_1053 = load i64, i64* %var_pc_before_951
  %fn_ret_1054 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_1052, i64 7, i64 %t64_1053, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_70

if_merge_70:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1055 = load i8*, i8** %param_code_940
  %len_res_1056 = call i64 @__omni_slice_len(i8* %col_ptr_1055)
  %div_zero_1058 = icmp eq i64 3, 0
  br i1 %div_zero_1058, label %div_throw_1058, label %div_ok_1058

div_throw_1058:
  %zde_ty_1058 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_1058 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_1058, i8* %zde_msg_1058)
  unreachable

div_ok_1058:
  %div_res_1058 = sdiv i64 %len_res_1056, 3
  store i64 %div_res_1058, i64* %var_after_1059
  %col_load_1060 = load i8*, i8** %param_code_940
  %t64_1061 = load i64, i64* %var_body_start_w_1048
  call void @__omni_slice_set(i8* %col_load_1060, i64 %t64_1061, i64 8)
  %t64_1062 = load i64, i64* %var_lazy_992
  %cond_1063 = icmp eq i64 %t64_1062, 1
  br i1 %cond_1063, label %if_then_71, label %if_else_71

if_then_71:
  %col_load_1064 = load i8*, i8** %param_code_940
  %t64_1065 = load i64, i64* %var_after_1059
  %t64_1066 = load i64, i64* %var_body_start_w_1048
  %t_1067 = add i64 %t64_1066, 1
  call void @__omni_slice_set(i8* %col_load_1064, i64 %t_1067, i64 %t64_1065)
  %col_load_1068 = load i8*, i8** %param_code_940
  %t64_1069 = load i64, i64* %var_pc_before_951
  %t_1070 = add i64 %t64_1069, 1
  %t64_1071 = load i64, i64* %var_body_start_w_1048
  %t_1072 = add i64 %t64_1071, 2
  call void @__omni_slice_set(i8* %col_load_1068, i64 %t_1072, i64 %t_1070)
  br label %if_merge_71

if_else_71:
  %col_load_1073 = load i8*, i8** %param_code_940
  %t64_1074 = load i64, i64* %var_pc_before_951
  %t_1075 = add i64 %t64_1074, 1
  %t64_1076 = load i64, i64* %var_body_start_w_1048
  %t_1077 = add i64 %t64_1076, 1
  call void @__omni_slice_set(i8* %col_load_1073, i64 %t_1077, i64 %t_1075)
  %col_load_1078 = load i8*, i8** %param_code_940
  %t64_1079 = load i64, i64* %var_after_1059
  %t64_1080 = load i64, i64* %var_body_start_w_1048
  %t_1081 = add i64 %t64_1080, 2
  call void @__omni_slice_set(i8* %col_load_1078, i64 %t_1081, i64 %t64_1079)
  br label %if_merge_71

if_merge_71:
  ret i64 1
if_merge_66:
  %t64_1082 = load i64, i64* %var_q_977
  %cond_1083 = icmp eq i64 %t64_1082, 123
  br i1 %cond_1083, label %if_then_72, label %if_merge_72

if_then_72:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1084 = load i8*, i8** %param_state_934
  %slice_get_1085 = call i64 @__omni_slice_get(i8* %col_ptr_1084, i64 0)
  store i64 %slice_get_1085, i64* %var_save_pos_1086
  %col_load_1087 = load i8*, i8** %param_state_934
  %col_ptr_1088 = load i8*, i8** %param_state_934
  %slice_get_1089 = call i64 @__omni_slice_get(i8* %col_ptr_1088, i64 0)
  %t_1090 = add i64 %slice_get_1089, 1
  call void @__omni_slice_set(i8* %col_load_1087, i64 0, i64 %t_1090)
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_1091 = load i8*, i8** %param_pat_929
  %p2i64_1092 = ptrtoint i8* %ptr_ld_1091 to i64
  %t64_1093 = load i64, i64* %param_plen_931
  %slice_ptr_1094 = load i8*, i8** %param_state_934
  %p2i64_1095 = ptrtoint i8* %slice_ptr_1094 to i64
  %fn_ret_1096 = call i64 @__omni_re_impl_re_parse_uint(i64 %p2i64_1092, i64 %t64_1093, i64 %p2i64_1095, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1096, i64* %var_min_r_1097
  %t64_1099 = load i64, i64* %var_min_r_1097
  %cond_1100 = icmp sge i64 %t64_1099, 0
  br i1 %cond_1100, label %sc_and_rhs_1098, label %sc_and_short_1098

sc_and_short_1098:
  br label %sc_and_merge_1098

sc_and_rhs_1098:
  %col_ptr_1101 = load i8*, i8** %param_state_934
  %slice_get_1102 = call i64 @__omni_slice_get(i8* %col_ptr_1101, i64 0)
  %t64_1103 = load i64, i64* %param_plen_931
  %cond_1104 = icmp slt i64 %slice_get_1102, %t64_1103
  br label %sc_and_done_1098

sc_and_done_1098:
  br label %sc_and_merge_1098

sc_and_merge_1098:
  %and_cond_1105 = phi i1 [ false, %sc_and_short_1098 ], [ %cond_1104, %sc_and_done_1098 ]
  br i1 %and_cond_1105, label %if_then_73, label %if_merge_73

if_then_73:
  call void @__omni_c_return_ptr(i8* null)
  %t64_1106 = load i64, i64* %var_min_r_1097
  store i64 %t64_1106, i64* %var_max_r_1107
  %ptr_ld_1108 = load i8*, i8** %param_pat_929
  %p2i64_1109 = ptrtoint i8* %ptr_ld_1108 to i64
  %col_ptr_1110 = load i8*, i8** %param_state_934
  %slice_get_1111 = call i64 @__omni_slice_get(i8* %col_ptr_1110, i64 0)
  %fn_ret_1112 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1109, i64 %slice_get_1111, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_1113 = icmp eq i64 %fn_ret_1112, 44
  br i1 %cond_1113, label %if_then_74, label %if_merge_74

if_then_74:
  %col_load_1114 = load i8*, i8** %param_state_934
  %col_ptr_1115 = load i8*, i8** %param_state_934
  %slice_get_1116 = call i64 @__omni_slice_get(i8* %col_ptr_1115, i64 0)
  %t_1117 = add i64 %slice_get_1116, 1
  call void @__omni_slice_set(i8* %col_load_1114, i64 0, i64 %t_1117)
  %col_ptr_1119 = load i8*, i8** %param_state_934
  %slice_get_1120 = call i64 @__omni_slice_get(i8* %col_ptr_1119, i64 0)
  %t64_1121 = load i64, i64* %param_plen_931
  %cond_1122 = icmp slt i64 %slice_get_1120, %t64_1121
  br i1 %cond_1122, label %sc_and_rhs_1118, label %sc_and_short_1118

sc_and_short_1118:
  br label %sc_and_merge_1118

sc_and_rhs_1118:
  %ptr_ld_1123 = load i8*, i8** %param_pat_929
  %p2i64_1124 = ptrtoint i8* %ptr_ld_1123 to i64
  %col_ptr_1125 = load i8*, i8** %param_state_934
  %slice_get_1126 = call i64 @__omni_slice_get(i8* %col_ptr_1125, i64 0)
  %fn_ret_1127 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1124, i64 %slice_get_1126, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_1128 = icmp eq i64 %fn_ret_1127, 125
  br label %sc_and_done_1118

sc_and_done_1118:
  br label %sc_and_merge_1118

sc_and_merge_1118:
  %and_cond_1129 = phi i1 [ false, %sc_and_short_1118 ], [ %cond_1128, %sc_and_done_1118 ]
  br i1 %and_cond_1129, label %if_then_75, label %if_else_75

if_then_75:
  call void @__omni_c_return_ptr(i8* null)
  store i64 -1, i64* %var_max_r_1107
  br label %if_merge_75

if_else_75:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_1130 = load i8*, i8** %param_pat_929
  %p2i64_1131 = ptrtoint i8* %ptr_ld_1130 to i64
  %t64_1132 = load i64, i64* %param_plen_931
  %slice_ptr_1133 = load i8*, i8** %param_state_934
  %p2i64_1134 = ptrtoint i8* %slice_ptr_1133 to i64
  %fn_ret_1135 = call i64 @__omni_re_impl_re_parse_uint(i64 %p2i64_1131, i64 %t64_1132, i64 %p2i64_1134, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1135, i64* %var_max_r_1107
  br label %if_merge_75

if_merge_75:
  br label %if_merge_74

if_merge_74:
  %col_ptr_1137 = load i8*, i8** %param_state_934
  %slice_get_1138 = call i64 @__omni_slice_get(i8* %col_ptr_1137, i64 0)
  %t64_1139 = load i64, i64* %param_plen_931
  %cond_1140 = icmp slt i64 %slice_get_1138, %t64_1139
  br i1 %cond_1140, label %sc_and_rhs_1136, label %sc_and_short_1136

sc_and_short_1136:
  br label %sc_and_merge_1136

sc_and_rhs_1136:
  %ptr_ld_1141 = load i8*, i8** %param_pat_929
  %p2i64_1142 = ptrtoint i8* %ptr_ld_1141 to i64
  %col_ptr_1143 = load i8*, i8** %param_state_934
  %slice_get_1144 = call i64 @__omni_slice_get(i8* %col_ptr_1143, i64 0)
  %fn_ret_1145 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1142, i64 %slice_get_1144, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_1146 = icmp eq i64 %fn_ret_1145, 125
  br label %sc_and_done_1136

sc_and_done_1136:
  br label %sc_and_merge_1136

sc_and_merge_1136:
  %and_cond_1147 = phi i1 [ false, %sc_and_short_1136 ], [ %cond_1146, %sc_and_done_1136 ]
  br i1 %and_cond_1147, label %if_then_76, label %if_merge_76

if_then_76:
  %col_load_1148 = load i8*, i8** %param_state_934
  %col_ptr_1149 = load i8*, i8** %param_state_934
  %slice_get_1150 = call i64 @__omni_slice_get(i8* %col_ptr_1149, i64 0)
  %t_1151 = add i64 %slice_get_1150, 1
  call void @__omni_slice_set(i8* %col_load_1148, i64 0, i64 %t_1151)
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_lazy_1152
  %col_ptr_1154 = load i8*, i8** %param_state_934
  %slice_get_1155 = call i64 @__omni_slice_get(i8* %col_ptr_1154, i64 0)
  %t64_1156 = load i64, i64* %param_plen_931
  %cond_1157 = icmp slt i64 %slice_get_1155, %t64_1156
  br i1 %cond_1157, label %sc_and_rhs_1153, label %sc_and_short_1153

sc_and_short_1153:
  br label %sc_and_merge_1153

sc_and_rhs_1153:
  %ptr_ld_1158 = load i8*, i8** %param_pat_929
  %p2i64_1159 = ptrtoint i8* %ptr_ld_1158 to i64
  %col_ptr_1160 = load i8*, i8** %param_state_934
  %slice_get_1161 = call i64 @__omni_slice_get(i8* %col_ptr_1160, i64 0)
  %fn_ret_1162 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1159, i64 %slice_get_1161, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_1163 = icmp eq i64 %fn_ret_1162, 63
  br label %sc_and_done_1153

sc_and_done_1153:
  br label %sc_and_merge_1153

sc_and_merge_1153:
  %and_cond_1164 = phi i1 [ false, %sc_and_short_1153 ], [ %cond_1163, %sc_and_done_1153 ]
  br i1 %and_cond_1164, label %if_then_77, label %if_merge_77

if_then_77:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_lazy_1152
  %col_load_1165 = load i8*, i8** %param_state_934
  %col_ptr_1166 = load i8*, i8** %param_state_934
  %slice_get_1167 = call i64 @__omni_slice_get(i8* %col_ptr_1166, i64 0)
  %t_1168 = add i64 %slice_get_1167, 1
  call void @__omni_slice_set(i8* %col_load_1165, i64 0, i64 %t_1168)
  br label %if_merge_77

if_merge_77:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1169 = load i8*, i8** %param_state_934
  %slice_get_1170 = call i64 @__omni_slice_get(i8* %col_ptr_1169, i64 0)
  store i64 %slice_get_1170, i64* %var_after_q_pos_1171
  %t64_1172 = load i64, i64* %var_min_r_1097
  %cond_1173 = icmp eq i64 %t64_1172, 0
  br i1 %cond_1173, label %if_then_78, label %if_else_78

if_then_78:
  br label %while_cond_79

while_cond_79:
  %col_ptr_1174 = load i8*, i8** %param_code_940
  %len_res_1175 = call i64 @__omni_slice_len(i8* %col_ptr_1174)
  %t64_1176 = load i64, i64* %var_pc_before_951
  %t_1177 = mul i64 %t64_1176, 3
  %cond_1178 = icmp sgt i64 %len_res_1175, %t_1177
  br i1 %cond_1178, label %while_body_79, label %while_exit_79

while_body_79:
  %raw_i8_inst_1179 = load i8*, i8** %param_code_940
  store i64 0, i64* %dynm_res_1180
  %dynm_pk_1180 = call i64 @__omni_ptr_kind(i8* %raw_i8_inst_1179)
  %dynm_ismp_1180 = icmp eq i64 %dynm_pk_1180, 2
  br i1 %dynm_ismp_1180, label %dynm_mp_1180, label %dynm_chk_sl_1180

dynm_mp_1180:
  br label %dynm_done_1180

dynm_chk_sl_1180:
  %dynm_issl_1180 = icmp eq i64 %dynm_pk_1180, 1
  br i1 %dynm_issl_1180, label %dynm_sl_1180, label %dynm_chk_str_1180

dynm_sl_1180:
  %dynm_spop_1181 = call i64 @__omni_slice_pop(i8* %raw_i8_inst_1179)
  store i64 %dynm_spop_1181, i64* %dynm_res_1180
  br label %dynm_done_1180

dynm_chk_str_1180:
  br label %dynm_done_1180

dynm_done_1180:
  %dynm_out_1180 = load i64, i64* %dynm_res_1180
  br label %while_cond_79

while_exit_79:
  %col_load_1182 = load i8*, i8** %param_state_934
  %t64_1183 = load i64, i64* %var_saved_group_cnt_946
  call void @__omni_slice_set(i8* %col_load_1182, i64 1, i64 %t64_1183)
  br label %if_merge_78

if_else_78:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_k_1184
  br label %while_cond_80

while_cond_80:
  %t64_1185 = load i64, i64* %var_k_1184
  %t64_1186 = load i64, i64* %var_min_r_1097
  %cond_1187 = icmp slt i64 %t64_1185, %t64_1186
  br i1 %cond_1187, label %while_body_80, label %while_exit_80

while_body_80:
  %col_load_1188 = load i8*, i8** %param_state_934
  %t64_1189 = load i64, i64* %var_atom_src_start_943
  call void @__omni_slice_set(i8* %col_load_1188, i64 0, i64 %t64_1189)
  %ptr_ld_1190 = load i8*, i8** %param_pat_929
  %p2i64_1191 = ptrtoint i8* %ptr_ld_1190 to i64
  %t64_1192 = load i64, i64* %var_atom_src_end_967
  %slice_ptr_1193 = load i8*, i8** %param_state_934
  %p2i64_1194 = ptrtoint i8* %slice_ptr_1193 to i64
  %slice_ptr_1195 = load i8*, i8** %param_cls_data_937
  %p2i64_1196 = ptrtoint i8* %slice_ptr_1195 to i64
  %slice_ptr_1197 = load i8*, i8** %param_code_940
  %p2i64_1198 = ptrtoint i8* %slice_ptr_1197 to i64
  %fn_ret_1199 = call i64 @__omni_re_impl_re_parse_atom(i64 %p2i64_1191, i64 %t64_1192, i64 %p2i64_1194, i64 %p2i64_1196, i64 %p2i64_1198, i64 -581005069656919554)
  call void @__omni_c_return_ptr(i8* null)
  %t64_1200 = load i64, i64* %var_k_1184
  %t_1201 = add i64 %t64_1200, 1
  store i64 %t_1201, i64* %var_k_1184
  br label %while_cond_80

while_exit_80:
  br label %if_merge_78

if_merge_78:
  %t64_1202 = load i64, i64* %var_max_r_1107
  %cond_1203 = icmp slt i64 %t64_1202, 0
  br i1 %cond_1203, label %if_then_81, label %if_else_81

if_then_81:
  call void @__omni_c_return_ptr(i8* null)
  %slice_ptr_1204 = load i8*, i8** %param_code_940
  %p2i64_1205 = ptrtoint i8* %slice_ptr_1204 to i64
  %fn_ret_1206 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_1205, i64 8, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1206, i64* %var_loop_sp_1207
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1208 = load i8*, i8** %param_code_940
  %len_res_1209 = call i64 @__omni_slice_len(i8* %col_ptr_1208)
  %div_zero_1211 = icmp eq i64 3, 0
  br i1 %div_zero_1211, label %div_throw_1211, label %div_ok_1211

div_throw_1211:
  %zde_ty_1211 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_1211 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_1211, i8* %zde_msg_1211)
  unreachable

div_ok_1211:
  %div_res_1211 = sdiv i64 %len_res_1209, 3
  store i64 %div_res_1211, i64* %var_body_pc_1212
  %col_load_1213 = load i8*, i8** %param_state_934
  %t64_1214 = load i64, i64* %var_atom_src_start_943
  call void @__omni_slice_set(i8* %col_load_1213, i64 0, i64 %t64_1214)
  %ptr_ld_1215 = load i8*, i8** %param_pat_929
  %p2i64_1216 = ptrtoint i8* %ptr_ld_1215 to i64
  %t64_1217 = load i64, i64* %var_atom_src_end_967
  %slice_ptr_1218 = load i8*, i8** %param_state_934
  %p2i64_1219 = ptrtoint i8* %slice_ptr_1218 to i64
  %slice_ptr_1220 = load i8*, i8** %param_cls_data_937
  %p2i64_1221 = ptrtoint i8* %slice_ptr_1220 to i64
  %slice_ptr_1222 = load i8*, i8** %param_code_940
  %p2i64_1223 = ptrtoint i8* %slice_ptr_1222 to i64
  %fn_ret_1224 = call i64 @__omni_re_impl_re_parse_atom(i64 %p2i64_1216, i64 %t64_1217, i64 %p2i64_1219, i64 %p2i64_1221, i64 %p2i64_1223, i64 -581005069656919554)
  %slice_ptr_1225 = load i8*, i8** %param_code_940
  %p2i64_1226 = ptrtoint i8* %slice_ptr_1225 to i64
  %t64_1227 = load i64, i64* %var_loop_sp_1207
  %fn_ret_1228 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_1226, i64 7, i64 %t64_1227, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1229 = load i8*, i8** %param_code_940
  %len_res_1230 = call i64 @__omni_slice_len(i8* %col_ptr_1229)
  %div_zero_1232 = icmp eq i64 3, 0
  br i1 %div_zero_1232, label %div_throw_1232, label %div_ok_1232

div_throw_1232:
  %zde_ty_1232 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_1232 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_1232, i8* %zde_msg_1232)
  unreachable

div_ok_1232:
  %div_res_1232 = sdiv i64 %len_res_1230, 3
  store i64 %div_res_1232, i64* %var_after_pc_1233
  %t64_1234 = load i64, i64* %var_lazy_1152
  %cond_1235 = icmp eq i64 %t64_1234, 1
  br i1 %cond_1235, label %if_then_82, label %if_else_82

if_then_82:
  %slice_ptr_1236 = load i8*, i8** %param_code_940
  %p2i64_1237 = ptrtoint i8* %slice_ptr_1236 to i64
  %t64_1238 = load i64, i64* %var_loop_sp_1207
  %t64_1239 = load i64, i64* %var_after_pc_1233
  %fn_ret_1240 = call i64 @__omni_re_impl_re_patch_a1(i64 %p2i64_1237, i64 %t64_1238, i64 %t64_1239, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_1241 = load i8*, i8** %param_code_940
  %p2i64_1242 = ptrtoint i8* %slice_ptr_1241 to i64
  %t64_1243 = load i64, i64* %var_loop_sp_1207
  %t64_1244 = load i64, i64* %var_body_pc_1212
  %fn_ret_1245 = call i64 @__omni_re_impl_re_patch_a2(i64 %p2i64_1242, i64 %t64_1243, i64 %t64_1244, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_82

if_else_82:
  %slice_ptr_1246 = load i8*, i8** %param_code_940
  %p2i64_1247 = ptrtoint i8* %slice_ptr_1246 to i64
  %t64_1248 = load i64, i64* %var_loop_sp_1207
  %t64_1249 = load i64, i64* %var_body_pc_1212
  %fn_ret_1250 = call i64 @__omni_re_impl_re_patch_a1(i64 %p2i64_1247, i64 %t64_1248, i64 %t64_1249, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_1251 = load i8*, i8** %param_code_940
  %p2i64_1252 = ptrtoint i8* %slice_ptr_1251 to i64
  %t64_1253 = load i64, i64* %var_loop_sp_1207
  %t64_1254 = load i64, i64* %var_after_pc_1233
  %fn_ret_1255 = call i64 @__omni_re_impl_re_patch_a2(i64 %p2i64_1252, i64 %t64_1253, i64 %t64_1254, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_82

if_merge_82:
  br label %if_merge_81

if_else_81:
  call void @__omni_c_return_ptr(i8* null)
  %t64_1256 = load i64, i64* %var_max_r_1107
  %t64_1257 = load i64, i64* %var_min_r_1097
  %t_1258 = sub i64 %t64_1256, %t64_1257
  store i64 %t_1258, i64* %var_opt_cnt_1259
  %slice_init_1261 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_1261, i8** %slice_var_opt_splits_1260
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_oi_1262
  br label %while_cond_83

while_cond_83:
  %t64_1263 = load i64, i64* %var_oi_1262
  %t64_1264 = load i64, i64* %var_opt_cnt_1259
  %cond_1265 = icmp slt i64 %t64_1263, %t64_1264
  br i1 %cond_1265, label %while_body_83, label %while_exit_83

while_body_83:
  call void @__omni_c_return_ptr(i8* null)
  %slice_ptr_1266 = load i8*, i8** %param_code_940
  %p2i64_1267 = ptrtoint i8* %slice_ptr_1266 to i64
  %fn_ret_1268 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_1267, i64 8, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1268, i64* %var_sp_1269
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1270 = load i8*, i8** %param_code_940
  %len_res_1271 = call i64 @__omni_slice_len(i8* %col_ptr_1270)
  %div_zero_1273 = icmp eq i64 3, 0
  br i1 %div_zero_1273, label %div_throw_1273, label %div_ok_1273

div_throw_1273:
  %zde_ty_1273 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_1273 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_1273, i8* %zde_msg_1273)
  unreachable

div_ok_1273:
  %div_res_1273 = sdiv i64 %len_res_1271, 3
  store i64 %div_res_1273, i64* %var_body_pc_1274
  %slice_load_1275 = load i8*, i8** %slice_var_opt_splits_1260
  %t64_1276 = load i64, i64* %var_sp_1269
  call void @__omni_slice_append_typed(i8* %slice_load_1275, i64 %t64_1276, i64 0)
  %slice_load_1277 = load i8*, i8** %slice_var_opt_splits_1260
  %t64_1278 = load i64, i64* %var_body_pc_1274
  call void @__omni_slice_append_typed(i8* %slice_load_1277, i64 %t64_1278, i64 0)
  %col_load_1279 = load i8*, i8** %param_state_934
  %t64_1280 = load i64, i64* %var_atom_src_start_943
  call void @__omni_slice_set(i8* %col_load_1279, i64 0, i64 %t64_1280)
  %ptr_ld_1281 = load i8*, i8** %param_pat_929
  %p2i64_1282 = ptrtoint i8* %ptr_ld_1281 to i64
  %t64_1283 = load i64, i64* %var_atom_src_end_967
  %slice_ptr_1284 = load i8*, i8** %param_state_934
  %p2i64_1285 = ptrtoint i8* %slice_ptr_1284 to i64
  %slice_ptr_1286 = load i8*, i8** %param_cls_data_937
  %p2i64_1287 = ptrtoint i8* %slice_ptr_1286 to i64
  %slice_ptr_1288 = load i8*, i8** %param_code_940
  %p2i64_1289 = ptrtoint i8* %slice_ptr_1288 to i64
  %fn_ret_1290 = call i64 @__omni_re_impl_re_parse_atom(i64 %p2i64_1282, i64 %t64_1283, i64 %p2i64_1285, i64 %p2i64_1287, i64 %p2i64_1289, i64 -581005069656919554)
  call void @__omni_c_return_ptr(i8* null)
  %t64_1291 = load i64, i64* %var_oi_1262
  %t_1292 = add i64 %t64_1291, 1
  store i64 %t_1292, i64* %var_oi_1262
  br label %while_cond_83

while_exit_83:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1293 = load i8*, i8** %param_code_940
  %len_res_1294 = call i64 @__omni_slice_len(i8* %col_ptr_1293)
  %div_zero_1296 = icmp eq i64 3, 0
  br i1 %div_zero_1296, label %div_throw_1296, label %div_ok_1296

div_throw_1296:
  %zde_ty_1296 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_1296 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_1296, i8* %zde_msg_1296)
  unreachable

div_ok_1296:
  %div_res_1296 = sdiv i64 %len_res_1294, 3
  store i64 %div_res_1296, i64* %var_end_pc_1297
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_pi_1298
  br label %while_cond_84

while_cond_84:
  %t64_1299 = load i64, i64* %var_pi_1298
  %col_ptr_1300 = load i8*, i8** %slice_var_opt_splits_1260
  %len_res_1301 = call i64 @__omni_slice_len(i8* %col_ptr_1300)
  %cond_1302 = icmp slt i64 %t64_1299, %len_res_1301
  br i1 %cond_1302, label %while_body_84, label %while_exit_84

while_body_84:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1303 = load i8*, i8** %slice_var_opt_splits_1260
  %t64_1304 = load i64, i64* %var_pi_1298
  %slice_get_1305 = call i64 @__omni_slice_get(i8* %col_ptr_1303, i64 %t64_1304)
  store i64 %slice_get_1305, i64* %var_sp_1306
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1307 = load i8*, i8** %slice_var_opt_splits_1260
  %t64_1308 = load i64, i64* %var_pi_1298
  %t_1309 = add i64 %t64_1308, 1
  %slice_get_1310 = call i64 @__omni_slice_get(i8* %col_ptr_1307, i64 %t_1309)
  store i64 %slice_get_1310, i64* %var_bpc_1311
  %t64_1312 = load i64, i64* %var_lazy_1152
  %cond_1313 = icmp eq i64 %t64_1312, 1
  br i1 %cond_1313, label %if_then_85, label %if_else_85

if_then_85:
  %slice_ptr_1314 = load i8*, i8** %param_code_940
  %p2i64_1315 = ptrtoint i8* %slice_ptr_1314 to i64
  %t64_1316 = load i64, i64* %var_sp_1306
  %t64_1317 = load i64, i64* %var_end_pc_1297
  %fn_ret_1318 = call i64 @__omni_re_impl_re_patch_a1(i64 %p2i64_1315, i64 %t64_1316, i64 %t64_1317, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_1319 = load i8*, i8** %param_code_940
  %p2i64_1320 = ptrtoint i8* %slice_ptr_1319 to i64
  %t64_1321 = load i64, i64* %var_sp_1306
  %t64_1322 = load i64, i64* %var_bpc_1311
  %fn_ret_1323 = call i64 @__omni_re_impl_re_patch_a2(i64 %p2i64_1320, i64 %t64_1321, i64 %t64_1322, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_85

if_else_85:
  %slice_ptr_1324 = load i8*, i8** %param_code_940
  %p2i64_1325 = ptrtoint i8* %slice_ptr_1324 to i64
  %t64_1326 = load i64, i64* %var_sp_1306
  %t64_1327 = load i64, i64* %var_bpc_1311
  %fn_ret_1328 = call i64 @__omni_re_impl_re_patch_a1(i64 %p2i64_1325, i64 %t64_1326, i64 %t64_1327, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_1329 = load i8*, i8** %param_code_940
  %p2i64_1330 = ptrtoint i8* %slice_ptr_1329 to i64
  %t64_1331 = load i64, i64* %var_sp_1306
  %t64_1332 = load i64, i64* %var_end_pc_1297
  %fn_ret_1333 = call i64 @__omni_re_impl_re_patch_a2(i64 %p2i64_1330, i64 %t64_1331, i64 %t64_1332, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  br label %if_merge_85

if_merge_85:
  call void @__omni_c_return_ptr(i8* null)
  %t64_1334 = load i64, i64* %var_pi_1298
  %t_1335 = add i64 %t64_1334, 2
  store i64 %t_1335, i64* %var_pi_1298
  br label %while_cond_84

while_exit_84:
  ; [RAII Slice Cleanup at Else Branch Exit]
  %clean_slice_1336 = load i8*, i8** %slice_var_opt_splits_1260
  store i8* null, i8** %slice_var_opt_splits_1260
  call void @__omni_slice_destroy(i8* %clean_slice_1336)
  br label %if_merge_81

if_merge_81:
  %col_load_1337 = load i8*, i8** %param_state_934
  %t64_1338 = load i64, i64* %var_after_q_pos_1171
  call void @__omni_slice_set(i8* %col_load_1337, i64 0, i64 %t64_1338)
  ret i64 1
if_merge_76:
  br label %if_merge_73

if_merge_73:
  %col_load_1339 = load i8*, i8** %param_state_934
  %t64_1340 = load i64, i64* %var_save_pos_1086
  call void @__omni_slice_set(i8* %col_load_1339, i64 0, i64 %t64_1340)
  br label %if_merge_72

if_merge_72:
  ret i64 1
}

define i64 @__omni_re_impl_re_parse_concat(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_pat_1343 = alloca i8*
  %param_plen_1345 = alloca i64
  %param_state_1348 = alloca i8*
  %param_cls_data_1351 = alloca i8*
  %param_code_1354 = alloca i8*
  %var_c_1364 = alloca i64
  %var_ok_1381 = alloca i64
  store i8* null, i8** %param_pat_1343
  store i8* null, i8** %param_state_1348
  store i8* null, i8** %param_cls_data_1351
  store i8* null, i8** %param_code_1354
  %param_unset_pat_1341 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_pat_1341 = select i1 %param_unset_pat_1341, i64 0, i64 %arg0
  %param_strp_pat_1342 = inttoptr i64 %param_dsel_pat_1341 to i8*
  store i8* %param_strp_pat_1342, i8** %param_pat_1343
  %param_unset_plen_1344 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_plen_1344 = select i1 %param_unset_plen_1344, i64 0, i64 %arg1
  store i64 %param_dsel_plen_1344, i64* %param_plen_1345
  %param_unset_state_1346 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_state_1346 = select i1 %param_unset_state_1346, i64 0, i64 %arg2
  %ptr_cast_state_1347 = inttoptr i64 %param_dsel_state_1346 to i8*
  store i8* %ptr_cast_state_1347, i8** %param_state_1348
  %param_unset_cls_data_1349 = icmp eq i64 %arg3, -581005069656919554
  %param_dsel_cls_data_1349 = select i1 %param_unset_cls_data_1349, i64 0, i64 %arg3
  %ptr_cast_cls_data_1350 = inttoptr i64 %param_dsel_cls_data_1349 to i8*
  store i8* %ptr_cast_cls_data_1350, i8** %param_cls_data_1351
  %param_unset_code_1352 = icmp eq i64 %arg4, -581005069656919554
  %param_dsel_code_1352 = select i1 %param_unset_code_1352, i64 0, i64 %arg4
  %ptr_cast_code_1353 = inttoptr i64 %param_dsel_code_1352 to i8*
  store i8* %ptr_cast_code_1353, i8** %param_code_1354
  br label %while_cond_86

while_cond_86:
  %col_ptr_1355 = load i8*, i8** %param_state_1348
  %slice_get_1356 = call i64 @__omni_slice_get(i8* %col_ptr_1355, i64 0)
  %t64_1357 = load i64, i64* %param_plen_1345
  %cond_1358 = icmp slt i64 %slice_get_1356, %t64_1357
  br i1 %cond_1358, label %while_body_86, label %while_exit_86

while_body_86:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_1359 = load i8*, i8** %param_pat_1343
  %p2i64_1360 = ptrtoint i8* %ptr_ld_1359 to i64
  %col_ptr_1361 = load i8*, i8** %param_state_1348
  %slice_get_1362 = call i64 @__omni_slice_get(i8* %col_ptr_1361, i64 0)
  %fn_ret_1363 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1360, i64 %slice_get_1362, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1363, i64* %var_c_1364
  %t64_1366 = load i64, i64* %var_c_1364
  %cond_1367 = icmp eq i64 %t64_1366, 124
  br i1 %cond_1367, label %sc_or_short_1365, label %sc_or_rhs_1365

sc_or_short_1365:
  br label %sc_or_merge_1365

sc_or_rhs_1365:
  %t64_1368 = load i64, i64* %var_c_1364
  %cond_1369 = icmp eq i64 %t64_1368, 41
  br label %sc_or_done_1365

sc_or_done_1365:
  br label %sc_or_merge_1365

sc_or_merge_1365:
  %or_cond_1370 = phi i1 [ true, %sc_or_short_1365 ], [ %cond_1369, %sc_or_done_1365 ]
  br i1 %or_cond_1370, label %if_then_87, label %if_merge_87

if_then_87:
  br label %while_exit_86
if_merge_87:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_1371 = load i8*, i8** %param_pat_1343
  %p2i64_1372 = ptrtoint i8* %ptr_ld_1371 to i64
  %t64_1373 = load i64, i64* %param_plen_1345
  %slice_ptr_1374 = load i8*, i8** %param_state_1348
  %p2i64_1375 = ptrtoint i8* %slice_ptr_1374 to i64
  %slice_ptr_1376 = load i8*, i8** %param_cls_data_1351
  %p2i64_1377 = ptrtoint i8* %slice_ptr_1376 to i64
  %slice_ptr_1378 = load i8*, i8** %param_code_1354
  %p2i64_1379 = ptrtoint i8* %slice_ptr_1378 to i64
  %fn_ret_1380 = call i64 @__omni_re_impl_re_parse_repeat(i64 %p2i64_1372, i64 %t64_1373, i64 %p2i64_1375, i64 %p2i64_1377, i64 %p2i64_1379, i64 -581005069656919554)
  store i64 %fn_ret_1380, i64* %var_ok_1381
  %t64_1382 = load i64, i64* %var_ok_1381
  %cond_1383 = icmp eq i64 %t64_1382, 0
  br i1 %cond_1383, label %if_then_88, label %if_merge_88

if_then_88:
  br label %while_exit_86
if_merge_88:
  br label %while_cond_86

while_exit_86:
  ret i64 0
}

define i64 @__omni_re_impl_re_parse_alt(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_pat_1386 = alloca i8*
  %param_plen_1388 = alloca i64
  %param_state_1391 = alloca i8*
  %param_cls_data_1394 = alloca i8*
  %param_code_1397 = alloca i8*
  %var_start_pc_1402 = alloca i64
  %slice_var_branch_jmps_1425 = alloca i8*
  %var_first_end_jmp_1430 = alloca i64
  %var_cur_split_pc_1448 = alloca i64
  %var_next_pc_1469 = alloca i64
  %var_b_start_1479 = alloca i64
  %var_j_end_1505 = alloca i64
  %var_merge_pc_1527 = alloca i64
  %var_ji_1528 = alloca i64
  store i8* null, i8** %param_pat_1386
  store i8* null, i8** %param_state_1391
  store i8* null, i8** %param_cls_data_1394
  store i8* null, i8** %param_code_1397
  store i8* null, i8** %slice_var_branch_jmps_1425
  %param_unset_pat_1384 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_pat_1384 = select i1 %param_unset_pat_1384, i64 0, i64 %arg0
  %param_strp_pat_1385 = inttoptr i64 %param_dsel_pat_1384 to i8*
  store i8* %param_strp_pat_1385, i8** %param_pat_1386
  %param_unset_plen_1387 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_plen_1387 = select i1 %param_unset_plen_1387, i64 0, i64 %arg1
  store i64 %param_dsel_plen_1387, i64* %param_plen_1388
  %param_unset_state_1389 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_state_1389 = select i1 %param_unset_state_1389, i64 0, i64 %arg2
  %ptr_cast_state_1390 = inttoptr i64 %param_dsel_state_1389 to i8*
  store i8* %ptr_cast_state_1390, i8** %param_state_1391
  %param_unset_cls_data_1392 = icmp eq i64 %arg3, -581005069656919554
  %param_dsel_cls_data_1392 = select i1 %param_unset_cls_data_1392, i64 0, i64 %arg3
  %ptr_cast_cls_data_1393 = inttoptr i64 %param_dsel_cls_data_1392 to i8*
  store i8* %ptr_cast_cls_data_1393, i8** %param_cls_data_1394
  %param_unset_code_1395 = icmp eq i64 %arg4, -581005069656919554
  %param_dsel_code_1395 = select i1 %param_unset_code_1395, i64 0, i64 %arg4
  %ptr_cast_code_1396 = inttoptr i64 %param_dsel_code_1395 to i8*
  store i8* %ptr_cast_code_1396, i8** %param_code_1397
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1398 = load i8*, i8** %param_code_1397
  %len_res_1399 = call i64 @__omni_slice_len(i8* %col_ptr_1398)
  %div_zero_1401 = icmp eq i64 3, 0
  br i1 %div_zero_1401, label %div_throw_1401, label %div_ok_1401

div_throw_1401:
  %zde_ty_1401 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_1401 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_1401, i8* %zde_msg_1401)
  unreachable

div_ok_1401:
  %div_res_1401 = sdiv i64 %len_res_1399, 3
  store i64 %div_res_1401, i64* %var_start_pc_1402
  %ptr_ld_1403 = load i8*, i8** %param_pat_1386
  %p2i64_1404 = ptrtoint i8* %ptr_ld_1403 to i64
  %t64_1405 = load i64, i64* %param_plen_1388
  %slice_ptr_1406 = load i8*, i8** %param_state_1391
  %p2i64_1407 = ptrtoint i8* %slice_ptr_1406 to i64
  %slice_ptr_1408 = load i8*, i8** %param_cls_data_1394
  %p2i64_1409 = ptrtoint i8* %slice_ptr_1408 to i64
  %slice_ptr_1410 = load i8*, i8** %param_code_1397
  %p2i64_1411 = ptrtoint i8* %slice_ptr_1410 to i64
  %fn_ret_1412 = call i64 @__omni_re_impl_re_parse_concat(i64 %p2i64_1404, i64 %t64_1405, i64 %p2i64_1407, i64 %p2i64_1409, i64 %p2i64_1411, i64 -581005069656919554)
  %col_ptr_1414 = load i8*, i8** %param_state_1391
  %slice_get_1415 = call i64 @__omni_slice_get(i8* %col_ptr_1414, i64 0)
  %t64_1416 = load i64, i64* %param_plen_1388
  %cond_1417 = icmp sge i64 %slice_get_1415, %t64_1416
  br i1 %cond_1417, label %sc_or_short_1413, label %sc_or_rhs_1413

sc_or_short_1413:
  br label %sc_or_merge_1413

sc_or_rhs_1413:
  %ptr_ld_1418 = load i8*, i8** %param_pat_1386
  %p2i64_1419 = ptrtoint i8* %ptr_ld_1418 to i64
  %col_ptr_1420 = load i8*, i8** %param_state_1391
  %slice_get_1421 = call i64 @__omni_slice_get(i8* %col_ptr_1420, i64 0)
  %fn_ret_1422 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1419, i64 %slice_get_1421, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_1423 = icmp ne i64 %fn_ret_1422, 124
  br label %sc_or_done_1413

sc_or_done_1413:
  br label %sc_or_merge_1413

sc_or_merge_1413:
  %or_cond_1424 = phi i1 [ true, %sc_or_short_1413 ], [ %cond_1423, %sc_or_done_1413 ]
  br i1 %or_cond_1424, label %if_then_89, label %if_merge_89

if_then_89:
  ret i64 0
if_merge_89:
  %slice_init_1426 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_1426, i8** %slice_var_branch_jmps_1425
  call void @__omni_c_return_ptr(i8* null)
  %slice_ptr_1427 = load i8*, i8** %param_code_1397
  %p2i64_1428 = ptrtoint i8* %slice_ptr_1427 to i64
  %fn_ret_1429 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_1428, i64 7, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1429, i64* %var_first_end_jmp_1430
  %slice_ptr_1431 = load i8*, i8** %param_code_1397
  %p2i64_1432 = ptrtoint i8* %slice_ptr_1431 to i64
  %t64_1433 = load i64, i64* %var_start_pc_1402
  %fn_ret_1434 = call i64 @__omni_re_impl_re_shift_code_from(i64 %p2i64_1432, i64 %t64_1433, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %slice_load_1435 = load i8*, i8** %slice_var_branch_jmps_1425
  %t64_1436 = load i64, i64* %var_first_end_jmp_1430
  %t_1437 = add i64 %t64_1436, 1
  call void @__omni_slice_append_typed(i8* %slice_load_1435, i64 %t_1437, i64 0)
  %col_load_1438 = load i8*, i8** %param_code_1397
  %t64_1439 = load i64, i64* %var_start_pc_1402
  %t_1440 = mul i64 %t64_1439, 3
  call void @__omni_slice_set(i8* %col_load_1438, i64 %t_1440, i64 8)
  %col_load_1441 = load i8*, i8** %param_code_1397
  %t64_1442 = load i64, i64* %var_start_pc_1402
  %t_1443 = add i64 %t64_1442, 1
  %t64_1444 = load i64, i64* %var_start_pc_1402
  %t_1445 = mul i64 %t64_1444, 3
  %t_1446 = add i64 %t_1445, 1
  call void @__omni_slice_set(i8* %col_load_1441, i64 %t_1446, i64 %t_1443)
  call void @__omni_c_return_ptr(i8* null)
  %t64_1447 = load i64, i64* %var_start_pc_1402
  store i64 %t64_1447, i64* %var_cur_split_pc_1448
  br label %while_cond_90

while_cond_90:
  %col_ptr_1450 = load i8*, i8** %param_state_1391
  %slice_get_1451 = call i64 @__omni_slice_get(i8* %col_ptr_1450, i64 0)
  %t64_1452 = load i64, i64* %param_plen_1388
  %cond_1453 = icmp slt i64 %slice_get_1451, %t64_1452
  br i1 %cond_1453, label %sc_and_rhs_1449, label %sc_and_short_1449

sc_and_short_1449:
  br label %sc_and_merge_1449

sc_and_rhs_1449:
  %ptr_ld_1454 = load i8*, i8** %param_pat_1386
  %p2i64_1455 = ptrtoint i8* %ptr_ld_1454 to i64
  %col_ptr_1456 = load i8*, i8** %param_state_1391
  %slice_get_1457 = call i64 @__omni_slice_get(i8* %col_ptr_1456, i64 0)
  %fn_ret_1458 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1455, i64 %slice_get_1457, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_1459 = icmp eq i64 %fn_ret_1458, 124
  br label %sc_and_done_1449

sc_and_done_1449:
  br label %sc_and_merge_1449

sc_and_merge_1449:
  %and_cond_1460 = phi i1 [ false, %sc_and_short_1449 ], [ %cond_1459, %sc_and_done_1449 ]
  br i1 %and_cond_1460, label %while_body_90, label %while_exit_90

while_body_90:
  %col_load_1461 = load i8*, i8** %param_state_1391
  %col_ptr_1462 = load i8*, i8** %param_state_1391
  %slice_get_1463 = call i64 @__omni_slice_get(i8* %col_ptr_1462, i64 0)
  %t_1464 = add i64 %slice_get_1463, 1
  call void @__omni_slice_set(i8* %col_load_1461, i64 0, i64 %t_1464)
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1465 = load i8*, i8** %param_code_1397
  %len_res_1466 = call i64 @__omni_slice_len(i8* %col_ptr_1465)
  %div_zero_1468 = icmp eq i64 3, 0
  br i1 %div_zero_1468, label %div_throw_1468, label %div_ok_1468

div_throw_1468:
  %zde_ty_1468 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_1468 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_1468, i8* %zde_msg_1468)
  unreachable

div_ok_1468:
  %div_res_1468 = sdiv i64 %len_res_1466, 3
  store i64 %div_res_1468, i64* %var_next_pc_1469
  %slice_ptr_1470 = load i8*, i8** %param_code_1397
  %p2i64_1471 = ptrtoint i8* %slice_ptr_1470 to i64
  %t64_1472 = load i64, i64* %var_cur_split_pc_1448
  %t64_1473 = load i64, i64* %var_next_pc_1469
  %fn_ret_1474 = call i64 @__omni_re_impl_re_patch_a2(i64 %p2i64_1471, i64 %t64_1472, i64 %t64_1473, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1475 = load i8*, i8** %param_code_1397
  %len_res_1476 = call i64 @__omni_slice_len(i8* %col_ptr_1475)
  %div_zero_1478 = icmp eq i64 3, 0
  br i1 %div_zero_1478, label %div_throw_1478, label %div_ok_1478

div_throw_1478:
  %zde_ty_1478 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_1478 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_1478, i8* %zde_msg_1478)
  unreachable

div_ok_1478:
  %div_res_1478 = sdiv i64 %len_res_1476, 3
  store i64 %div_res_1478, i64* %var_b_start_1479
  %ptr_ld_1480 = load i8*, i8** %param_pat_1386
  %p2i64_1481 = ptrtoint i8* %ptr_ld_1480 to i64
  %t64_1482 = load i64, i64* %param_plen_1388
  %slice_ptr_1483 = load i8*, i8** %param_state_1391
  %p2i64_1484 = ptrtoint i8* %slice_ptr_1483 to i64
  %slice_ptr_1485 = load i8*, i8** %param_cls_data_1394
  %p2i64_1486 = ptrtoint i8* %slice_ptr_1485 to i64
  %slice_ptr_1487 = load i8*, i8** %param_code_1397
  %p2i64_1488 = ptrtoint i8* %slice_ptr_1487 to i64
  %fn_ret_1489 = call i64 @__omni_re_impl_re_parse_concat(i64 %p2i64_1481, i64 %t64_1482, i64 %p2i64_1484, i64 %p2i64_1486, i64 %p2i64_1488, i64 -581005069656919554)
  %col_ptr_1491 = load i8*, i8** %param_state_1391
  %slice_get_1492 = call i64 @__omni_slice_get(i8* %col_ptr_1491, i64 0)
  %t64_1493 = load i64, i64* %param_plen_1388
  %cond_1494 = icmp slt i64 %slice_get_1492, %t64_1493
  br i1 %cond_1494, label %sc_and_rhs_1490, label %sc_and_short_1490

sc_and_short_1490:
  br label %sc_and_merge_1490

sc_and_rhs_1490:
  %ptr_ld_1495 = load i8*, i8** %param_pat_1386
  %p2i64_1496 = ptrtoint i8* %ptr_ld_1495 to i64
  %col_ptr_1497 = load i8*, i8** %param_state_1391
  %slice_get_1498 = call i64 @__omni_slice_get(i8* %col_ptr_1497, i64 0)
  %fn_ret_1499 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1496, i64 %slice_get_1498, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_1500 = icmp eq i64 %fn_ret_1499, 124
  br label %sc_and_done_1490

sc_and_done_1490:
  br label %sc_and_merge_1490

sc_and_merge_1490:
  %and_cond_1501 = phi i1 [ false, %sc_and_short_1490 ], [ %cond_1500, %sc_and_done_1490 ]
  br i1 %and_cond_1501, label %if_then_91, label %if_merge_91

if_then_91:
  call void @__omni_c_return_ptr(i8* null)
  %slice_ptr_1502 = load i8*, i8** %param_code_1397
  %p2i64_1503 = ptrtoint i8* %slice_ptr_1502 to i64
  %fn_ret_1504 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_1503, i64 7, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1504, i64* %var_j_end_1505
  %slice_ptr_1506 = load i8*, i8** %param_code_1397
  %p2i64_1507 = ptrtoint i8* %slice_ptr_1506 to i64
  %t64_1508 = load i64, i64* %var_b_start_1479
  %fn_ret_1509 = call i64 @__omni_re_impl_re_shift_code_from(i64 %p2i64_1507, i64 %t64_1508, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %col_load_1510 = load i8*, i8** %param_code_1397
  %t64_1511 = load i64, i64* %var_b_start_1479
  %t_1512 = mul i64 %t64_1511, 3
  call void @__omni_slice_set(i8* %col_load_1510, i64 %t_1512, i64 8)
  %col_load_1513 = load i8*, i8** %param_code_1397
  %t64_1514 = load i64, i64* %var_b_start_1479
  %t_1515 = add i64 %t64_1514, 1
  %t64_1516 = load i64, i64* %var_b_start_1479
  %t_1517 = mul i64 %t64_1516, 3
  %t_1518 = add i64 %t_1517, 1
  call void @__omni_slice_set(i8* %col_load_1513, i64 %t_1518, i64 %t_1515)
  %slice_load_1519 = load i8*, i8** %slice_var_branch_jmps_1425
  %t64_1520 = load i64, i64* %var_j_end_1505
  %t_1521 = add i64 %t64_1520, 1
  call void @__omni_slice_append_typed(i8* %slice_load_1519, i64 %t_1521, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_1522 = load i64, i64* %var_b_start_1479
  store i64 %t64_1522, i64* %var_cur_split_pc_1448
  br label %if_merge_91

if_merge_91:
  br label %while_cond_90

while_exit_90:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1523 = load i8*, i8** %param_code_1397
  %len_res_1524 = call i64 @__omni_slice_len(i8* %col_ptr_1523)
  %div_zero_1526 = icmp eq i64 3, 0
  br i1 %div_zero_1526, label %div_throw_1526, label %div_ok_1526

div_throw_1526:
  %zde_ty_1526 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_1526 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_1526, i8* %zde_msg_1526)
  unreachable

div_ok_1526:
  %div_res_1526 = sdiv i64 %len_res_1524, 3
  store i64 %div_res_1526, i64* %var_merge_pc_1527
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_ji_1528
  br label %while_cond_92

while_cond_92:
  %t64_1529 = load i64, i64* %var_ji_1528
  %col_ptr_1530 = load i8*, i8** %slice_var_branch_jmps_1425
  %len_res_1531 = call i64 @__omni_slice_len(i8* %col_ptr_1530)
  %cond_1532 = icmp slt i64 %t64_1529, %len_res_1531
  br i1 %cond_1532, label %while_body_92, label %while_exit_92

while_body_92:
  %slice_ptr_1533 = load i8*, i8** %param_code_1397
  %p2i64_1534 = ptrtoint i8* %slice_ptr_1533 to i64
  %col_ptr_1535 = load i8*, i8** %slice_var_branch_jmps_1425
  %t64_1536 = load i64, i64* %var_ji_1528
  %slice_get_1537 = call i64 @__omni_slice_get(i8* %col_ptr_1535, i64 %t64_1536)
  %t64_1538 = load i64, i64* %var_merge_pc_1527
  %fn_ret_1539 = call i64 @__omni_re_impl_re_patch_a1(i64 %p2i64_1534, i64 %slice_get_1537, i64 %t64_1538, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  call void @__omni_c_return_ptr(i8* null)
  %t64_1540 = load i64, i64* %var_ji_1528
  %t_1541 = add i64 %t64_1540, 1
  store i64 %t_1541, i64* %var_ji_1528
  br label %while_cond_92

while_exit_92:
  ; [RAII Slice Cleanup at Return]
  %clean_slice_1542 = load i8*, i8** %slice_var_branch_jmps_1425
  store i8* null, i8** %slice_var_branch_jmps_1425
  call void @__omni_slice_destroy(i8* %clean_slice_1542)
  ret i64 0
}

define i64 @__omni_re_impl___omni_regex_compile(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_pattern_1545 = alloca i8*
  %param_flags_1547 = alloca i64
  %slice_var_code_1548 = alloca i8*
  %slice_var_cls_data_1550 = alloca i8*
  %var_plen_1554 = alloca i64
  %slice_var_state_1555 = alloca i8*
  %slice_var_out_1577 = alloca i8*
  %var_cw_1581 = alloca i64
  %var_ci_1590 = alloca i64
  %var_clen_1602 = alloca i64
  %var_ki_1603 = alloca i64
  store i8* null, i8** %param_pattern_1545
  store i8* null, i8** %slice_var_code_1548
  store i8* null, i8** %slice_var_cls_data_1550
  store i8* null, i8** %slice_var_state_1555
  store i8* null, i8** %slice_var_out_1577
  %param_unset_pattern_1543 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_pattern_1543 = select i1 %param_unset_pattern_1543, i64 0, i64 %arg0
  %param_strp_pattern_1544 = inttoptr i64 %param_dsel_pattern_1543 to i8*
  store i8* %param_strp_pattern_1544, i8** %param_pattern_1545
  %param_unset_flags_1546 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_flags_1546 = select i1 %param_unset_flags_1546, i64 0, i64 %arg1
  store i64 %param_dsel_flags_1546, i64* %param_flags_1547
  %slice_init_1549 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_1549, i8** %slice_var_code_1548
  %slice_init_1551 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_1551, i8** %slice_var_cls_data_1550
  call void @__omni_c_return_ptr(i8* null)
  %var_str_ptr_1552 = load i8*, i8** %param_pattern_1545
  %str_len_1553 = call i64 @__omni_str_len(i8* %var_str_ptr_1552)
  store i64 %str_len_1553, i64* %var_plen_1554
  %slice_init_1556 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_1556, i8** %slice_var_state_1555
  call void @__omni_slice_append_typed(i8* %slice_init_1556, i64 0, i64 0)
  call void @__omni_slice_append_typed(i8* %slice_init_1556, i64 1, i64 0)
  %t64_1557 = load i64, i64* %param_flags_1547
  call void @__omni_slice_append_typed(i8* %slice_init_1556, i64 %t64_1557, i64 0)
  %slice_ptr_1558 = load i8*, i8** %slice_var_code_1548
  %p2i64_1559 = ptrtoint i8* %slice_ptr_1558 to i64
  %fn_ret_1560 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_1559, i64 9, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  %ptr_ld_1561 = load i8*, i8** %param_pattern_1545
  %p2i64_1562 = ptrtoint i8* %ptr_ld_1561 to i64
  %t64_1563 = load i64, i64* %var_plen_1554
  %slice_ptr_1564 = load i8*, i8** %slice_var_state_1555
  %p2i64_1565 = ptrtoint i8* %slice_ptr_1564 to i64
  %slice_ptr_1566 = load i8*, i8** %slice_var_cls_data_1550
  %p2i64_1567 = ptrtoint i8* %slice_ptr_1566 to i64
  %slice_ptr_1568 = load i8*, i8** %slice_var_code_1548
  %p2i64_1569 = ptrtoint i8* %slice_ptr_1568 to i64
  %fn_ret_1570 = call i64 @__omni_re_impl_re_parse_alt(i64 %p2i64_1562, i64 %t64_1563, i64 %p2i64_1565, i64 %p2i64_1567, i64 %p2i64_1569, i64 -581005069656919554)
  %slice_ptr_1571 = load i8*, i8** %slice_var_code_1548
  %p2i64_1572 = ptrtoint i8* %slice_ptr_1571 to i64
  %fn_ret_1573 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_1572, i64 9, i64 1, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  %slice_ptr_1574 = load i8*, i8** %slice_var_code_1548
  %p2i64_1575 = ptrtoint i8* %slice_ptr_1574 to i64
  %fn_ret_1576 = call i64 @__omni_re_impl_re_emit(i64 %p2i64_1575, i64 10, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  %slice_init_1578 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_1578, i8** %slice_var_out_1577
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1579 = load i8*, i8** %slice_var_code_1548
  %len_res_1580 = call i64 @__omni_slice_len(i8* %col_ptr_1579)
  store i64 %len_res_1580, i64* %var_cw_1581
  %slice_load_1582 = load i8*, i8** %slice_var_out_1577
  %t64_1583 = load i64, i64* %var_cw_1581
  call void @__omni_slice_append_typed(i8* %slice_load_1582, i64 %t64_1583, i64 0)
  %slice_load_1584 = load i8*, i8** %slice_var_out_1577
  %col_ptr_1585 = load i8*, i8** %slice_var_state_1555
  %slice_get_1586 = call i64 @__omni_slice_get(i8* %col_ptr_1585, i64 1)
  call void @__omni_slice_append_typed(i8* %slice_load_1584, i64 %slice_get_1586, i64 0)
  %slice_load_1587 = load i8*, i8** %slice_var_out_1577
  %col_ptr_1588 = load i8*, i8** %slice_var_state_1555
  %slice_get_1589 = call i64 @__omni_slice_get(i8* %col_ptr_1588, i64 2)
  call void @__omni_slice_append_typed(i8* %slice_load_1587, i64 %slice_get_1589, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_ci_1590
  br label %while_cond_93

while_cond_93:
  %t64_1591 = load i64, i64* %var_ci_1590
  %t64_1592 = load i64, i64* %var_cw_1581
  %cond_1593 = icmp slt i64 %t64_1591, %t64_1592
  br i1 %cond_1593, label %while_body_93, label %while_exit_93

while_body_93:
  %slice_load_1594 = load i8*, i8** %slice_var_out_1577
  %col_ptr_1595 = load i8*, i8** %slice_var_code_1548
  %t64_1596 = load i64, i64* %var_ci_1590
  %slice_get_1597 = call i64 @__omni_slice_get(i8* %col_ptr_1595, i64 %t64_1596)
  call void @__omni_slice_append_typed(i8* %slice_load_1594, i64 %slice_get_1597, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_1598 = load i64, i64* %var_ci_1590
  %t_1599 = add i64 %t64_1598, 1
  store i64 %t_1599, i64* %var_ci_1590
  br label %while_cond_93

while_exit_93:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1600 = load i8*, i8** %slice_var_cls_data_1550
  %len_res_1601 = call i64 @__omni_slice_len(i8* %col_ptr_1600)
  store i64 %len_res_1601, i64* %var_clen_1602
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_ki_1603
  br label %while_cond_94

while_cond_94:
  %t64_1604 = load i64, i64* %var_ki_1603
  %t64_1605 = load i64, i64* %var_clen_1602
  %cond_1606 = icmp slt i64 %t64_1604, %t64_1605
  br i1 %cond_1606, label %while_body_94, label %while_exit_94

while_body_94:
  %slice_load_1607 = load i8*, i8** %slice_var_out_1577
  %col_ptr_1608 = load i8*, i8** %slice_var_cls_data_1550
  %t64_1609 = load i64, i64* %var_ki_1603
  %slice_get_1610 = call i64 @__omni_slice_get(i8* %col_ptr_1608, i64 %t64_1609)
  call void @__omni_slice_append_typed(i8* %slice_load_1607, i64 %slice_get_1610, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_1611 = load i64, i64* %var_ki_1603
  %t_1612 = add i64 %t64_1611, 1
  store i64 %t_1612, i64* %var_ki_1603
  br label %while_cond_94

while_exit_94:
  %ret_ptr_ld_1613 = load i8*, i8** %slice_var_out_1577
  call void @__omni_c_return_ptr(i8* %ret_ptr_ld_1613)
  %ret_ptr_i64_1614 = ptrtoint i8* %ret_ptr_ld_1613 to i64
  ; [RAII Slice Cleanup at Return]
  %clean_slice_1615 = load i8*, i8** %slice_var_state_1555
  store i8* null, i8** %slice_var_state_1555
  call void @__omni_slice_destroy(i8* %clean_slice_1615)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_1616 = load i8*, i8** %slice_var_cls_data_1550
  store i8* null, i8** %slice_var_cls_data_1550
  call void @__omni_slice_destroy(i8* %clean_slice_1616)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_1617 = load i8*, i8** %slice_var_code_1548
  store i8* null, i8** %slice_var_code_1548
  call void @__omni_slice_destroy(i8* %clean_slice_1617)
  ret i64 %ret_ptr_i64_1614
}

define i64 @__omni_re_impl_re_match_class(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_re_obj_1620 = alloca i8*
  %param_cls_base_1622 = alloca i64
  %param_c_off_1624 = alloca i64
  %param_ch_1627 = alloca i8*
  %param_icase_1629 = alloca i64
  %padd_res_p_1632 = alloca i64
  %padd_idx_p_1632 = alloca i64
  %var_base_1633 = alloca i64
  %var_cnt_1637 = alloca i64
  %var_i_1638 = alloca i64
  %padd_res_p_1647 = alloca i64
  %padd_idx_p_1647 = alloca i64
  %var_lo_1649 = alloca i64
  %padd_res_p_1655 = alloca i64
  %padd_idx_p_1655 = alloca i64
  %var_hi_1657 = alloca i64
  %var_lc_1673 = alloca i64
  %var_llo_1676 = alloca i64
  %var_lhi_1679 = alloca i64
  store i8* null, i8** %param_re_obj_1620
  store i8* null, i8** %param_ch_1627
  %param_unset_re_obj_1618 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_re_obj_1618 = select i1 %param_unset_re_obj_1618, i64 0, i64 %arg0
  %ptr_cast_re_obj_1619 = inttoptr i64 %param_dsel_re_obj_1618 to i8*
  store i8* %ptr_cast_re_obj_1619, i8** %param_re_obj_1620
  %param_unset_cls_base_1621 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_cls_base_1621 = select i1 %param_unset_cls_base_1621, i64 0, i64 %arg1
  store i64 %param_dsel_cls_base_1621, i64* %param_cls_base_1622
  %param_unset_c_off_1623 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_c_off_1623 = select i1 %param_unset_c_off_1623, i64 0, i64 %arg2
  store i64 %param_dsel_c_off_1623, i64* %param_c_off_1624
  %param_unset_ch_1625 = icmp eq i64 %arg3, -581005069656919554
  %param_dsel_ch_1625 = select i1 %param_unset_ch_1625, i64 0, i64 %arg3
  %ptr_cast_ch_1626 = inttoptr i64 %param_dsel_ch_1625 to i8*
  store i8* %ptr_cast_ch_1626, i8** %param_ch_1627
  %param_unset_icase_1628 = icmp eq i64 %arg4, -581005069656919554
  %param_dsel_icase_1628 = select i1 %param_unset_icase_1628, i64 0, i64 %arg4
  store i64 %param_dsel_icase_1628, i64* %param_icase_1629
  call void @__omni_c_return_ptr(i8* null)
  %t64_1630 = load i64, i64* %param_cls_base_1622
  %t64_1631 = load i64, i64* %param_c_off_1624
  %padd_lp_1632 = inttoptr i64 %t64_1630 to i8*
  %padd_rp_1632 = inttoptr i64 %t64_1631 to i8*
  %padd_lk_1632 = call i64 @__omni_ptr_kind(i8* %padd_lp_1632)
  %padd_rk_1632 = call i64 @__omni_ptr_kind(i8* %padd_rp_1632)
  %padd_sll_1632 = icmp eq i64 %padd_lk_1632, 1
  %padd_slr_1632 = icmp eq i64 %padd_rk_1632, 1
  %padd_bsl_1632 = and i1 %padd_sll_1632, %padd_slr_1632
  br i1 %padd_bsl_1632, label %padd_sl_1632, label %padd_chk_st_1632

padd_sl_1632:
  %padd_ll_1632 = call i64 @__omni_slice_len(i8* %padd_lp_1632)
  %padd_rl_1632 = call i64 @__omni_slice_len(i8* %padd_rp_1632)
  %padd_tl_1632 = add i64 %padd_ll_1632, %padd_rl_1632
  %padd_cap_1632 = add i64 %padd_tl_1632, 4
  %padd_out_sl_1632 = call i8* @__omni_slice_create(i64 %padd_cap_1632)
  store i64 0, i64* %padd_idx_p_1632
  br label %padd_sl_l1_1632

padd_sl_l1_1632:
  %padd_i1_1632 = load i64, i64* %padd_idx_p_1632
  %padd_c1_1632 = icmp slt i64 %padd_i1_1632, %padd_ll_1632
  br i1 %padd_c1_1632, label %padd_sl_b1_1632, label %padd_sl_l2_init_1632

padd_sl_b1_1632:
  %padd_e1_1632 = call i64 @__omni_slice_get(i8* %padd_lp_1632, i64 %padd_i1_1632)
  call void @__omni_slice_append(i8* %padd_out_sl_1632, i64 %padd_e1_1632)
  %padd_n1_1632 = add i64 %padd_i1_1632, 1
  store i64 %padd_n1_1632, i64* %padd_idx_p_1632
  br label %padd_sl_l1_1632

padd_sl_l2_init_1632:
  store i64 0, i64* %padd_idx_p_1632
  br label %padd_sl_l2_1632

padd_sl_l2_1632:
  %padd_i2_1632 = load i64, i64* %padd_idx_p_1632
  %padd_c2_1632 = icmp slt i64 %padd_i2_1632, %padd_rl_1632
  br i1 %padd_c2_1632, label %padd_sl_b2_1632, label %padd_sl_end_1632

padd_sl_b2_1632:
  %padd_e2_1632 = call i64 @__omni_slice_get(i8* %padd_rp_1632, i64 %padd_i2_1632)
  call void @__omni_slice_append(i8* %padd_out_sl_1632, i64 %padd_e2_1632)
  %padd_n2_1632 = add i64 %padd_i2_1632, 1
  store i64 %padd_n2_1632, i64* %padd_idx_p_1632
  br label %padd_sl_l2_1632

padd_sl_end_1632:
  call void @__omni_c_return_ptr(i8* %padd_out_sl_1632)
  %padd_sl64_1632 = ptrtoint i8* %padd_out_sl_1632 to i64
  store i64 %padd_sl64_1632, i64* %padd_res_p_1632
  br label %padd_done_1632

padd_chk_st_1632:
  %padd_stl_1632 = icmp eq i64 %padd_lk_1632, 6
  %padd_str_1632 = icmp eq i64 %padd_rk_1632, 6
  %padd_bst_1632 = and i1 %padd_stl_1632, %padd_str_1632
  br i1 %padd_bst_1632, label %padd_st_1632, label %padd_int_1632

padd_st_1632:
  %padd_sc_1632 = call i8* @__omni_str_concat(i8* %padd_lp_1632, i8* %padd_rp_1632)
  call void @__omni_c_return_ptr(i8* %padd_sc_1632)
  %padd_st64_1632 = ptrtoint i8* %padd_sc_1632 to i64
  store i64 %padd_st64_1632, i64* %padd_res_p_1632
  br label %padd_done_1632

padd_int_1632:
  %padd_iv_1632 = add i64 %t64_1630, %t64_1631
  store i64 %padd_iv_1632, i64* %padd_res_p_1632
  br label %padd_done_1632

padd_done_1632:
  %padd_out_1632 = load i64, i64* %padd_res_p_1632
  store i64 %padd_out_1632, i64* %var_base_1633
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1634 = load i8*, i8** %param_re_obj_1620
  %t64_1635 = load i64, i64* %var_base_1633
  %slice_get_1636 = call i64 @__omni_slice_get(i8* %col_ptr_1634, i64 %t64_1635)
  store i64 %slice_get_1636, i64* %var_cnt_1637
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_i_1638
  br label %while_cond_95

while_cond_95:
  %t64_1639 = load i64, i64* %var_i_1638
  %t64_1640 = load i64, i64* %var_cnt_1637
  %cond_1641 = icmp slt i64 %t64_1639, %t64_1640
  br i1 %cond_1641, label %while_body_95, label %while_exit_95

while_body_95:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1642 = load i8*, i8** %param_re_obj_1620
  %t64_1643 = load i64, i64* %var_base_1633
  %t_1644 = add i64 %t64_1643, 1
  %t64_1645 = load i64, i64* %var_i_1638
  %t_1646 = mul i64 %t64_1645, 2
  %padd_lp_1647 = inttoptr i64 %t_1644 to i8*
  %padd_rp_1647 = inttoptr i64 %t_1646 to i8*
  %padd_lk_1647 = call i64 @__omni_ptr_kind(i8* %padd_lp_1647)
  %padd_rk_1647 = call i64 @__omni_ptr_kind(i8* %padd_rp_1647)
  %padd_sll_1647 = icmp eq i64 %padd_lk_1647, 1
  %padd_slr_1647 = icmp eq i64 %padd_rk_1647, 1
  %padd_bsl_1647 = and i1 %padd_sll_1647, %padd_slr_1647
  br i1 %padd_bsl_1647, label %padd_sl_1647, label %padd_chk_st_1647

padd_sl_1647:
  %padd_ll_1647 = call i64 @__omni_slice_len(i8* %padd_lp_1647)
  %padd_rl_1647 = call i64 @__omni_slice_len(i8* %padd_rp_1647)
  %padd_tl_1647 = add i64 %padd_ll_1647, %padd_rl_1647
  %padd_cap_1647 = add i64 %padd_tl_1647, 4
  %padd_out_sl_1647 = call i8* @__omni_slice_create(i64 %padd_cap_1647)
  store i64 0, i64* %padd_idx_p_1647
  br label %padd_sl_l1_1647

padd_sl_l1_1647:
  %padd_i1_1647 = load i64, i64* %padd_idx_p_1647
  %padd_c1_1647 = icmp slt i64 %padd_i1_1647, %padd_ll_1647
  br i1 %padd_c1_1647, label %padd_sl_b1_1647, label %padd_sl_l2_init_1647

padd_sl_b1_1647:
  %padd_e1_1647 = call i64 @__omni_slice_get(i8* %padd_lp_1647, i64 %padd_i1_1647)
  call void @__omni_slice_append(i8* %padd_out_sl_1647, i64 %padd_e1_1647)
  %padd_n1_1647 = add i64 %padd_i1_1647, 1
  store i64 %padd_n1_1647, i64* %padd_idx_p_1647
  br label %padd_sl_l1_1647

padd_sl_l2_init_1647:
  store i64 0, i64* %padd_idx_p_1647
  br label %padd_sl_l2_1647

padd_sl_l2_1647:
  %padd_i2_1647 = load i64, i64* %padd_idx_p_1647
  %padd_c2_1647 = icmp slt i64 %padd_i2_1647, %padd_rl_1647
  br i1 %padd_c2_1647, label %padd_sl_b2_1647, label %padd_sl_end_1647

padd_sl_b2_1647:
  %padd_e2_1647 = call i64 @__omni_slice_get(i8* %padd_rp_1647, i64 %padd_i2_1647)
  call void @__omni_slice_append(i8* %padd_out_sl_1647, i64 %padd_e2_1647)
  %padd_n2_1647 = add i64 %padd_i2_1647, 1
  store i64 %padd_n2_1647, i64* %padd_idx_p_1647
  br label %padd_sl_l2_1647

padd_sl_end_1647:
  call void @__omni_c_return_ptr(i8* %padd_out_sl_1647)
  %padd_sl64_1647 = ptrtoint i8* %padd_out_sl_1647 to i64
  store i64 %padd_sl64_1647, i64* %padd_res_p_1647
  br label %padd_done_1647

padd_chk_st_1647:
  %padd_stl_1647 = icmp eq i64 %padd_lk_1647, 6
  %padd_str_1647 = icmp eq i64 %padd_rk_1647, 6
  %padd_bst_1647 = and i1 %padd_stl_1647, %padd_str_1647
  br i1 %padd_bst_1647, label %padd_st_1647, label %padd_int_1647

padd_st_1647:
  %padd_sc_1647 = call i8* @__omni_str_concat(i8* %padd_lp_1647, i8* %padd_rp_1647)
  call void @__omni_c_return_ptr(i8* %padd_sc_1647)
  %padd_st64_1647 = ptrtoint i8* %padd_sc_1647 to i64
  store i64 %padd_st64_1647, i64* %padd_res_p_1647
  br label %padd_done_1647

padd_int_1647:
  %padd_iv_1647 = add i64 %t_1644, %t_1646
  store i64 %padd_iv_1647, i64* %padd_res_p_1647
  br label %padd_done_1647

padd_done_1647:
  %padd_out_1647 = load i64, i64* %padd_res_p_1647
  %slice_get_1648 = call i64 @__omni_slice_get(i8* %col_ptr_1642, i64 %padd_out_1647)
  store i64 %slice_get_1648, i64* %var_lo_1649
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1650 = load i8*, i8** %param_re_obj_1620
  %t64_1651 = load i64, i64* %var_base_1633
  %t_1652 = add i64 %t64_1651, 2
  %t64_1653 = load i64, i64* %var_i_1638
  %t_1654 = mul i64 %t64_1653, 2
  %padd_lp_1655 = inttoptr i64 %t_1652 to i8*
  %padd_rp_1655 = inttoptr i64 %t_1654 to i8*
  %padd_lk_1655 = call i64 @__omni_ptr_kind(i8* %padd_lp_1655)
  %padd_rk_1655 = call i64 @__omni_ptr_kind(i8* %padd_rp_1655)
  %padd_sll_1655 = icmp eq i64 %padd_lk_1655, 1
  %padd_slr_1655 = icmp eq i64 %padd_rk_1655, 1
  %padd_bsl_1655 = and i1 %padd_sll_1655, %padd_slr_1655
  br i1 %padd_bsl_1655, label %padd_sl_1655, label %padd_chk_st_1655

padd_sl_1655:
  %padd_ll_1655 = call i64 @__omni_slice_len(i8* %padd_lp_1655)
  %padd_rl_1655 = call i64 @__omni_slice_len(i8* %padd_rp_1655)
  %padd_tl_1655 = add i64 %padd_ll_1655, %padd_rl_1655
  %padd_cap_1655 = add i64 %padd_tl_1655, 4
  %padd_out_sl_1655 = call i8* @__omni_slice_create(i64 %padd_cap_1655)
  store i64 0, i64* %padd_idx_p_1655
  br label %padd_sl_l1_1655

padd_sl_l1_1655:
  %padd_i1_1655 = load i64, i64* %padd_idx_p_1655
  %padd_c1_1655 = icmp slt i64 %padd_i1_1655, %padd_ll_1655
  br i1 %padd_c1_1655, label %padd_sl_b1_1655, label %padd_sl_l2_init_1655

padd_sl_b1_1655:
  %padd_e1_1655 = call i64 @__omni_slice_get(i8* %padd_lp_1655, i64 %padd_i1_1655)
  call void @__omni_slice_append(i8* %padd_out_sl_1655, i64 %padd_e1_1655)
  %padd_n1_1655 = add i64 %padd_i1_1655, 1
  store i64 %padd_n1_1655, i64* %padd_idx_p_1655
  br label %padd_sl_l1_1655

padd_sl_l2_init_1655:
  store i64 0, i64* %padd_idx_p_1655
  br label %padd_sl_l2_1655

padd_sl_l2_1655:
  %padd_i2_1655 = load i64, i64* %padd_idx_p_1655
  %padd_c2_1655 = icmp slt i64 %padd_i2_1655, %padd_rl_1655
  br i1 %padd_c2_1655, label %padd_sl_b2_1655, label %padd_sl_end_1655

padd_sl_b2_1655:
  %padd_e2_1655 = call i64 @__omni_slice_get(i8* %padd_rp_1655, i64 %padd_i2_1655)
  call void @__omni_slice_append(i8* %padd_out_sl_1655, i64 %padd_e2_1655)
  %padd_n2_1655 = add i64 %padd_i2_1655, 1
  store i64 %padd_n2_1655, i64* %padd_idx_p_1655
  br label %padd_sl_l2_1655

padd_sl_end_1655:
  call void @__omni_c_return_ptr(i8* %padd_out_sl_1655)
  %padd_sl64_1655 = ptrtoint i8* %padd_out_sl_1655 to i64
  store i64 %padd_sl64_1655, i64* %padd_res_p_1655
  br label %padd_done_1655

padd_chk_st_1655:
  %padd_stl_1655 = icmp eq i64 %padd_lk_1655, 6
  %padd_str_1655 = icmp eq i64 %padd_rk_1655, 6
  %padd_bst_1655 = and i1 %padd_stl_1655, %padd_str_1655
  br i1 %padd_bst_1655, label %padd_st_1655, label %padd_int_1655

padd_st_1655:
  %padd_sc_1655 = call i8* @__omni_str_concat(i8* %padd_lp_1655, i8* %padd_rp_1655)
  call void @__omni_c_return_ptr(i8* %padd_sc_1655)
  %padd_st64_1655 = ptrtoint i8* %padd_sc_1655 to i64
  store i64 %padd_st64_1655, i64* %padd_res_p_1655
  br label %padd_done_1655

padd_int_1655:
  %padd_iv_1655 = add i64 %t_1652, %t_1654
  store i64 %padd_iv_1655, i64* %padd_res_p_1655
  br label %padd_done_1655

padd_done_1655:
  %padd_out_1655 = load i64, i64* %padd_res_p_1655
  %slice_get_1656 = call i64 @__omni_slice_get(i8* %col_ptr_1650, i64 %padd_out_1655)
  store i64 %slice_get_1656, i64* %var_hi_1657
  %ptr_ld_1659 = load i8*, i8** %param_ch_1627
  %t64_1660 = load i64, i64* %var_lo_1649
  %p2i64_1662 = ptrtoint i8* %ptr_ld_1659 to i64
  %cond_1661 = icmp sge i64 %p2i64_1662, %t64_1660
  br i1 %cond_1661, label %sc_and_rhs_1658, label %sc_and_short_1658

sc_and_short_1658:
  br label %sc_and_merge_1658

sc_and_rhs_1658:
  %ptr_ld_1663 = load i8*, i8** %param_ch_1627
  %t64_1664 = load i64, i64* %var_hi_1657
  %p2i64_1666 = ptrtoint i8* %ptr_ld_1663 to i64
  %cond_1665 = icmp sle i64 %p2i64_1666, %t64_1664
  br label %sc_and_done_1658

sc_and_done_1658:
  br label %sc_and_merge_1658

sc_and_merge_1658:
  %and_cond_1667 = phi i1 [ false, %sc_and_short_1658 ], [ %cond_1665, %sc_and_done_1658 ]
  br i1 %and_cond_1667, label %if_then_96, label %if_merge_96

if_then_96:
  ret i64 1
if_merge_96:
  %t64_1668 = load i64, i64* %param_icase_1629
  %cond_1669 = icmp ne i64 %t64_1668, 0
  br i1 %cond_1669, label %if_then_97, label %if_merge_97

if_then_97:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_1670 = load i8*, i8** %param_ch_1627
  %p2i64_1671 = ptrtoint i8* %ptr_ld_1670 to i64
  %fn_ret_1672 = call i64 @__omni_re_impl_re_to_lower(i64 %p2i64_1671, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1672, i64* %var_lc_1673
  call void @__omni_c_return_ptr(i8* null)
  %t64_1674 = load i64, i64* %var_lo_1649
  %fn_ret_1675 = call i64 @__omni_re_impl_re_to_lower(i64 %t64_1674, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1675, i64* %var_llo_1676
  call void @__omni_c_return_ptr(i8* null)
  %t64_1677 = load i64, i64* %var_hi_1657
  %fn_ret_1678 = call i64 @__omni_re_impl_re_to_lower(i64 %t64_1677, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1678, i64* %var_lhi_1679
  %t64_1681 = load i64, i64* %var_lc_1673
  %t64_1682 = load i64, i64* %var_llo_1676
  %cond_1683 = icmp sge i64 %t64_1681, %t64_1682
  br i1 %cond_1683, label %sc_and_rhs_1680, label %sc_and_short_1680

sc_and_short_1680:
  br label %sc_and_merge_1680

sc_and_rhs_1680:
  %t64_1684 = load i64, i64* %var_lc_1673
  %t64_1685 = load i64, i64* %var_lhi_1679
  %cond_1686 = icmp sle i64 %t64_1684, %t64_1685
  br label %sc_and_done_1680

sc_and_done_1680:
  br label %sc_and_merge_1680

sc_and_merge_1680:
  %and_cond_1687 = phi i1 [ false, %sc_and_short_1680 ], [ %cond_1686, %sc_and_done_1680 ]
  br i1 %and_cond_1687, label %if_then_98, label %if_merge_98

if_then_98:
  ret i64 1
if_merge_98:
  br label %if_merge_97

if_merge_97:
  call void @__omni_c_return_ptr(i8* null)
  %t64_1688 = load i64, i64* %var_i_1638
  %t_1689 = add i64 %t64_1688, 1
  store i64 %t_1689, i64* %var_i_1638
  br label %while_cond_95

while_exit_95:
  ret i64 0
}

define i64 @__omni_re_impl_re_add_thread(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5, i64 %arg6, i64 %arg7, i64 %arg8, i64 %arg9, i64 %arg10, i64 %arg11, i64 %arg12) {
entry:
  %param_re_obj_1692 = alloca i8*
  %param_text_1695 = alloca i8*
  %param_tlen_1697 = alloca i64
  %param_sp_1699 = alloca i64
  %param_flags_1701 = alloca i64
  %param_nslots_1703 = alloca i64
  %param_pc_1705 = alloca i64
  %param_src_slots_1708 = alloca i8*
  %param_src_off_1710 = alloca i64
  %param_tlist_pc_1713 = alloca i8*
  %param_tlist_slots_1716 = alloca i8*
  %param_visited_1719 = alloca i8*
  %param_gen_1721 = alloca i64
  %var_op_1735 = alloca i64
  %var_a1_1742 = alloca i64
  %var_a2_1749 = alloca i64
  %slice_var_tmp_1816 = alloca i8*
  %var_si_1818 = alloca i64
  %padd_res_p_1826 = alloca i64
  %padd_idx_p_1826 = alloca i64
  %var_ok_1859 = alloca i64
  %var_ok_1902 = alloca i64
  %var_prev_w_1945 = alloca i64
  %var_next_w_1954 = alloca i64
  %var_is_b_1963 = alloca i64
  %var_ci_2004 = alloca i64
  %padd_res_p_2012 = alloca i64
  %padd_idx_p_2012 = alloca i64
  store i8* null, i8** %param_re_obj_1692
  store i8* null, i8** %param_text_1695
  store i8* null, i8** %param_src_slots_1708
  store i8* null, i8** %param_tlist_pc_1713
  store i8* null, i8** %param_tlist_slots_1716
  store i8* null, i8** %param_visited_1719
  store i8* null, i8** %slice_var_tmp_1816
  %param_unset_re_obj_1690 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_re_obj_1690 = select i1 %param_unset_re_obj_1690, i64 0, i64 %arg0
  %ptr_cast_re_obj_1691 = inttoptr i64 %param_dsel_re_obj_1690 to i8*
  store i8* %ptr_cast_re_obj_1691, i8** %param_re_obj_1692
  %param_unset_text_1693 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_text_1693 = select i1 %param_unset_text_1693, i64 0, i64 %arg1
  %param_strp_text_1694 = inttoptr i64 %param_dsel_text_1693 to i8*
  store i8* %param_strp_text_1694, i8** %param_text_1695
  %param_unset_tlen_1696 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_tlen_1696 = select i1 %param_unset_tlen_1696, i64 0, i64 %arg2
  store i64 %param_dsel_tlen_1696, i64* %param_tlen_1697
  %param_unset_sp_1698 = icmp eq i64 %arg3, -581005069656919554
  %param_dsel_sp_1698 = select i1 %param_unset_sp_1698, i64 0, i64 %arg3
  store i64 %param_dsel_sp_1698, i64* %param_sp_1699
  %param_unset_flags_1700 = icmp eq i64 %arg4, -581005069656919554
  %param_dsel_flags_1700 = select i1 %param_unset_flags_1700, i64 0, i64 %arg4
  store i64 %param_dsel_flags_1700, i64* %param_flags_1701
  %param_unset_nslots_1702 = icmp eq i64 %arg5, -581005069656919554
  %param_dsel_nslots_1702 = select i1 %param_unset_nslots_1702, i64 0, i64 %arg5
  store i64 %param_dsel_nslots_1702, i64* %param_nslots_1703
  %param_unset_pc_1704 = icmp eq i64 %arg6, -581005069656919554
  %param_dsel_pc_1704 = select i1 %param_unset_pc_1704, i64 0, i64 %arg6
  store i64 %param_dsel_pc_1704, i64* %param_pc_1705
  %param_unset_src_slots_1706 = icmp eq i64 %arg7, -581005069656919554
  %param_dsel_src_slots_1706 = select i1 %param_unset_src_slots_1706, i64 0, i64 %arg7
  %ptr_cast_src_slots_1707 = inttoptr i64 %param_dsel_src_slots_1706 to i8*
  store i8* %ptr_cast_src_slots_1707, i8** %param_src_slots_1708
  %param_unset_src_off_1709 = icmp eq i64 %arg8, -581005069656919554
  %param_dsel_src_off_1709 = select i1 %param_unset_src_off_1709, i64 0, i64 %arg8
  store i64 %param_dsel_src_off_1709, i64* %param_src_off_1710
  %param_unset_tlist_pc_1711 = icmp eq i64 %arg9, -581005069656919554
  %param_dsel_tlist_pc_1711 = select i1 %param_unset_tlist_pc_1711, i64 0, i64 %arg9
  %ptr_cast_tlist_pc_1712 = inttoptr i64 %param_dsel_tlist_pc_1711 to i8*
  store i8* %ptr_cast_tlist_pc_1712, i8** %param_tlist_pc_1713
  %param_unset_tlist_slots_1714 = icmp eq i64 %arg10, -581005069656919554
  %param_dsel_tlist_slots_1714 = select i1 %param_unset_tlist_slots_1714, i64 0, i64 %arg10
  %ptr_cast_tlist_slots_1715 = inttoptr i64 %param_dsel_tlist_slots_1714 to i8*
  store i8* %ptr_cast_tlist_slots_1715, i8** %param_tlist_slots_1716
  %param_unset_visited_1717 = icmp eq i64 %arg11, -581005069656919554
  %param_dsel_visited_1717 = select i1 %param_unset_visited_1717, i64 0, i64 %arg11
  %ptr_cast_visited_1718 = inttoptr i64 %param_dsel_visited_1717 to i8*
  store i8* %ptr_cast_visited_1718, i8** %param_visited_1719
  %param_unset_gen_1720 = icmp eq i64 %arg12, -581005069656919554
  %param_dsel_gen_1720 = select i1 %param_unset_gen_1720, i64 0, i64 %arg12
  store i64 %param_dsel_gen_1720, i64* %param_gen_1721
  %col_ptr_1722 = load i8*, i8** %param_visited_1719
  %t64_1723 = load i64, i64* %param_pc_1705
  %slice_get_1724 = call i64 @__omni_slice_get(i8* %col_ptr_1722, i64 %t64_1723)
  %t64_1725 = load i64, i64* %param_gen_1721
  %cond_1726 = icmp eq i64 %slice_get_1724, %t64_1725
  br i1 %cond_1726, label %if_then_99, label %if_merge_99

if_then_99:
  ret i64 0
if_merge_99:
  %col_load_1727 = load i8*, i8** %param_visited_1719
  %t64_1728 = load i64, i64* %param_gen_1721
  %t64_1729 = load i64, i64* %param_pc_1705
  call void @__omni_slice_set(i8* %col_load_1727, i64 %t64_1729, i64 %t64_1728)
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1730 = load i8*, i8** %param_re_obj_1692
  %t64_1731 = load i64, i64* %param_pc_1705
  %t_1732 = mul i64 %t64_1731, 3
  %t_1733 = add i64 3, %t_1732
  %slice_get_1734 = call i64 @__omni_slice_get(i8* %col_ptr_1730, i64 %t_1733)
  store i64 %slice_get_1734, i64* %var_op_1735
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1736 = load i8*, i8** %param_re_obj_1692
  %t64_1737 = load i64, i64* %param_pc_1705
  %t_1738 = mul i64 %t64_1737, 3
  %t_1739 = add i64 3, %t_1738
  %t_1740 = add i64 %t_1739, 1
  %slice_get_1741 = call i64 @__omni_slice_get(i8* %col_ptr_1736, i64 %t_1740)
  store i64 %slice_get_1741, i64* %var_a1_1742
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_1743 = load i8*, i8** %param_re_obj_1692
  %t64_1744 = load i64, i64* %param_pc_1705
  %t_1745 = mul i64 %t64_1744, 3
  %t_1746 = add i64 3, %t_1745
  %t_1747 = add i64 %t_1746, 2
  %slice_get_1748 = call i64 @__omni_slice_get(i8* %col_ptr_1743, i64 %t_1747)
  store i64 %slice_get_1748, i64* %var_a2_1749
  %t64_1750 = load i64, i64* %var_op_1735
  %cond_1751 = icmp eq i64 %t64_1750, 7
  br i1 %cond_1751, label %if_then_100, label %if_merge_100

if_then_100:
  %slice_ptr_1752 = load i8*, i8** %param_re_obj_1692
  %p2i64_1753 = ptrtoint i8* %slice_ptr_1752 to i64
  %ptr_ld_1754 = load i8*, i8** %param_text_1695
  %p2i64_1755 = ptrtoint i8* %ptr_ld_1754 to i64
  %t64_1756 = load i64, i64* %param_tlen_1697
  %t64_1757 = load i64, i64* %param_sp_1699
  %t64_1758 = load i64, i64* %param_flags_1701
  %t64_1759 = load i64, i64* %param_nslots_1703
  %t64_1760 = load i64, i64* %var_a1_1742
  %slice_ptr_1761 = load i8*, i8** %param_src_slots_1708
  %p2i64_1762 = ptrtoint i8* %slice_ptr_1761 to i64
  %t64_1763 = load i64, i64* %param_src_off_1710
  %slice_ptr_1764 = load i8*, i8** %param_tlist_pc_1713
  %p2i64_1765 = ptrtoint i8* %slice_ptr_1764 to i64
  %slice_ptr_1766 = load i8*, i8** %param_tlist_slots_1716
  %p2i64_1767 = ptrtoint i8* %slice_ptr_1766 to i64
  %slice_ptr_1768 = load i8*, i8** %param_visited_1719
  %p2i64_1769 = ptrtoint i8* %slice_ptr_1768 to i64
  %t64_1770 = load i64, i64* %param_gen_1721
  %fn_ret_1771 = call i64 @__omni_re_impl_re_add_thread(i64 %p2i64_1753, i64 %p2i64_1755, i64 %t64_1756, i64 %t64_1757, i64 %t64_1758, i64 %t64_1759, i64 %t64_1760, i64 %p2i64_1762, i64 %t64_1763, i64 %p2i64_1765, i64 %p2i64_1767, i64 %p2i64_1769, i64 %t64_1770)
  ret i64 %fn_ret_1771
if_merge_100:
  %t64_1772 = load i64, i64* %var_op_1735
  %cond_1773 = icmp eq i64 %t64_1772, 8
  br i1 %cond_1773, label %if_then_101, label %if_merge_101

if_then_101:
  %slice_ptr_1774 = load i8*, i8** %param_re_obj_1692
  %p2i64_1775 = ptrtoint i8* %slice_ptr_1774 to i64
  %ptr_ld_1776 = load i8*, i8** %param_text_1695
  %p2i64_1777 = ptrtoint i8* %ptr_ld_1776 to i64
  %t64_1778 = load i64, i64* %param_tlen_1697
  %t64_1779 = load i64, i64* %param_sp_1699
  %t64_1780 = load i64, i64* %param_flags_1701
  %t64_1781 = load i64, i64* %param_nslots_1703
  %t64_1782 = load i64, i64* %var_a1_1742
  %slice_ptr_1783 = load i8*, i8** %param_src_slots_1708
  %p2i64_1784 = ptrtoint i8* %slice_ptr_1783 to i64
  %t64_1785 = load i64, i64* %param_src_off_1710
  %slice_ptr_1786 = load i8*, i8** %param_tlist_pc_1713
  %p2i64_1787 = ptrtoint i8* %slice_ptr_1786 to i64
  %slice_ptr_1788 = load i8*, i8** %param_tlist_slots_1716
  %p2i64_1789 = ptrtoint i8* %slice_ptr_1788 to i64
  %slice_ptr_1790 = load i8*, i8** %param_visited_1719
  %p2i64_1791 = ptrtoint i8* %slice_ptr_1790 to i64
  %t64_1792 = load i64, i64* %param_gen_1721
  %fn_ret_1793 = call i64 @__omni_re_impl_re_add_thread(i64 %p2i64_1775, i64 %p2i64_1777, i64 %t64_1778, i64 %t64_1779, i64 %t64_1780, i64 %t64_1781, i64 %t64_1782, i64 %p2i64_1784, i64 %t64_1785, i64 %p2i64_1787, i64 %p2i64_1789, i64 %p2i64_1791, i64 %t64_1792)
  %slice_ptr_1794 = load i8*, i8** %param_re_obj_1692
  %p2i64_1795 = ptrtoint i8* %slice_ptr_1794 to i64
  %ptr_ld_1796 = load i8*, i8** %param_text_1695
  %p2i64_1797 = ptrtoint i8* %ptr_ld_1796 to i64
  %t64_1798 = load i64, i64* %param_tlen_1697
  %t64_1799 = load i64, i64* %param_sp_1699
  %t64_1800 = load i64, i64* %param_flags_1701
  %t64_1801 = load i64, i64* %param_nslots_1703
  %t64_1802 = load i64, i64* %var_a2_1749
  %slice_ptr_1803 = load i8*, i8** %param_src_slots_1708
  %p2i64_1804 = ptrtoint i8* %slice_ptr_1803 to i64
  %t64_1805 = load i64, i64* %param_src_off_1710
  %slice_ptr_1806 = load i8*, i8** %param_tlist_pc_1713
  %p2i64_1807 = ptrtoint i8* %slice_ptr_1806 to i64
  %slice_ptr_1808 = load i8*, i8** %param_tlist_slots_1716
  %p2i64_1809 = ptrtoint i8* %slice_ptr_1808 to i64
  %slice_ptr_1810 = load i8*, i8** %param_visited_1719
  %p2i64_1811 = ptrtoint i8* %slice_ptr_1810 to i64
  %t64_1812 = load i64, i64* %param_gen_1721
  %fn_ret_1813 = call i64 @__omni_re_impl_re_add_thread(i64 %p2i64_1795, i64 %p2i64_1797, i64 %t64_1798, i64 %t64_1799, i64 %t64_1800, i64 %t64_1801, i64 %t64_1802, i64 %p2i64_1804, i64 %t64_1805, i64 %p2i64_1807, i64 %p2i64_1809, i64 %p2i64_1811, i64 %t64_1812)
  ret i64 %fn_ret_1813
if_merge_101:
  %t64_1814 = load i64, i64* %var_op_1735
  %cond_1815 = icmp eq i64 %t64_1814, 9
  br i1 %cond_1815, label %if_then_102, label %if_merge_102

if_then_102:
  %slice_init_1817 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_1817, i8** %slice_var_tmp_1816
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_si_1818
  br label %while_cond_103

while_cond_103:
  %t64_1819 = load i64, i64* %var_si_1818
  %t64_1820 = load i64, i64* %param_nslots_1703
  %cond_1821 = icmp slt i64 %t64_1819, %t64_1820
  br i1 %cond_1821, label %while_body_103, label %while_exit_103

while_body_103:
  %slice_load_1822 = load i8*, i8** %slice_var_tmp_1816
  %col_ptr_1823 = load i8*, i8** %param_src_slots_1708
  %t64_1824 = load i64, i64* %param_src_off_1710
  %t64_1825 = load i64, i64* %var_si_1818
  %padd_lp_1826 = inttoptr i64 %t64_1824 to i8*
  %padd_rp_1826 = inttoptr i64 %t64_1825 to i8*
  %padd_lk_1826 = call i64 @__omni_ptr_kind(i8* %padd_lp_1826)
  %padd_rk_1826 = call i64 @__omni_ptr_kind(i8* %padd_rp_1826)
  %padd_sll_1826 = icmp eq i64 %padd_lk_1826, 1
  %padd_slr_1826 = icmp eq i64 %padd_rk_1826, 1
  %padd_bsl_1826 = and i1 %padd_sll_1826, %padd_slr_1826
  br i1 %padd_bsl_1826, label %padd_sl_1826, label %padd_chk_st_1826

padd_sl_1826:
  %padd_ll_1826 = call i64 @__omni_slice_len(i8* %padd_lp_1826)
  %padd_rl_1826 = call i64 @__omni_slice_len(i8* %padd_rp_1826)
  %padd_tl_1826 = add i64 %padd_ll_1826, %padd_rl_1826
  %padd_cap_1826 = add i64 %padd_tl_1826, 4
  %padd_out_sl_1826 = call i8* @__omni_slice_create(i64 %padd_cap_1826)
  store i64 0, i64* %padd_idx_p_1826
  br label %padd_sl_l1_1826

padd_sl_l1_1826:
  %padd_i1_1826 = load i64, i64* %padd_idx_p_1826
  %padd_c1_1826 = icmp slt i64 %padd_i1_1826, %padd_ll_1826
  br i1 %padd_c1_1826, label %padd_sl_b1_1826, label %padd_sl_l2_init_1826

padd_sl_b1_1826:
  %padd_e1_1826 = call i64 @__omni_slice_get(i8* %padd_lp_1826, i64 %padd_i1_1826)
  call void @__omni_slice_append(i8* %padd_out_sl_1826, i64 %padd_e1_1826)
  %padd_n1_1826 = add i64 %padd_i1_1826, 1
  store i64 %padd_n1_1826, i64* %padd_idx_p_1826
  br label %padd_sl_l1_1826

padd_sl_l2_init_1826:
  store i64 0, i64* %padd_idx_p_1826
  br label %padd_sl_l2_1826

padd_sl_l2_1826:
  %padd_i2_1826 = load i64, i64* %padd_idx_p_1826
  %padd_c2_1826 = icmp slt i64 %padd_i2_1826, %padd_rl_1826
  br i1 %padd_c2_1826, label %padd_sl_b2_1826, label %padd_sl_end_1826

padd_sl_b2_1826:
  %padd_e2_1826 = call i64 @__omni_slice_get(i8* %padd_rp_1826, i64 %padd_i2_1826)
  call void @__omni_slice_append(i8* %padd_out_sl_1826, i64 %padd_e2_1826)
  %padd_n2_1826 = add i64 %padd_i2_1826, 1
  store i64 %padd_n2_1826, i64* %padd_idx_p_1826
  br label %padd_sl_l2_1826

padd_sl_end_1826:
  call void @__omni_c_return_ptr(i8* %padd_out_sl_1826)
  %padd_sl64_1826 = ptrtoint i8* %padd_out_sl_1826 to i64
  store i64 %padd_sl64_1826, i64* %padd_res_p_1826
  br label %padd_done_1826

padd_chk_st_1826:
  %padd_stl_1826 = icmp eq i64 %padd_lk_1826, 6
  %padd_str_1826 = icmp eq i64 %padd_rk_1826, 6
  %padd_bst_1826 = and i1 %padd_stl_1826, %padd_str_1826
  br i1 %padd_bst_1826, label %padd_st_1826, label %padd_int_1826

padd_st_1826:
  %padd_sc_1826 = call i8* @__omni_str_concat(i8* %padd_lp_1826, i8* %padd_rp_1826)
  call void @__omni_c_return_ptr(i8* %padd_sc_1826)
  %padd_st64_1826 = ptrtoint i8* %padd_sc_1826 to i64
  store i64 %padd_st64_1826, i64* %padd_res_p_1826
  br label %padd_done_1826

padd_int_1826:
  %padd_iv_1826 = add i64 %t64_1824, %t64_1825
  store i64 %padd_iv_1826, i64* %padd_res_p_1826
  br label %padd_done_1826

padd_done_1826:
  %padd_out_1826 = load i64, i64* %padd_res_p_1826
  %slice_get_1827 = call i64 @__omni_slice_get(i8* %col_ptr_1823, i64 %padd_out_1826)
  call void @__omni_slice_append_typed(i8* %slice_load_1822, i64 %slice_get_1827, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_1828 = load i64, i64* %var_si_1818
  %t_1829 = add i64 %t64_1828, 1
  store i64 %t_1829, i64* %var_si_1818
  br label %while_cond_103

while_exit_103:
  %t64_1830 = load i64, i64* %var_a1_1742
  %t64_1831 = load i64, i64* %param_nslots_1703
  %cond_1832 = icmp slt i64 %t64_1830, %t64_1831
  br i1 %cond_1832, label %if_then_104, label %if_merge_104

if_then_104:
  %col_load_1833 = load i8*, i8** %slice_var_tmp_1816
  %t64_1834 = load i64, i64* %param_sp_1699
  %t64_1835 = load i64, i64* %var_a1_1742
  call void @__omni_slice_set(i8* %col_load_1833, i64 %t64_1835, i64 %t64_1834)
  br label %if_merge_104

if_merge_104:
  %slice_ptr_1836 = load i8*, i8** %param_re_obj_1692
  %p2i64_1837 = ptrtoint i8* %slice_ptr_1836 to i64
  %ptr_ld_1838 = load i8*, i8** %param_text_1695
  %p2i64_1839 = ptrtoint i8* %ptr_ld_1838 to i64
  %t64_1840 = load i64, i64* %param_tlen_1697
  %t64_1841 = load i64, i64* %param_sp_1699
  %t64_1842 = load i64, i64* %param_flags_1701
  %t64_1843 = load i64, i64* %param_nslots_1703
  %t64_1844 = load i64, i64* %param_pc_1705
  %t_1845 = add i64 %t64_1844, 1
  %slice_ptr_1846 = load i8*, i8** %slice_var_tmp_1816
  %p2i64_1847 = ptrtoint i8* %slice_ptr_1846 to i64
  %slice_ptr_1848 = load i8*, i8** %param_tlist_pc_1713
  %p2i64_1849 = ptrtoint i8* %slice_ptr_1848 to i64
  %slice_ptr_1850 = load i8*, i8** %param_tlist_slots_1716
  %p2i64_1851 = ptrtoint i8* %slice_ptr_1850 to i64
  %slice_ptr_1852 = load i8*, i8** %param_visited_1719
  %p2i64_1853 = ptrtoint i8* %slice_ptr_1852 to i64
  %t64_1854 = load i64, i64* %param_gen_1721
  %fn_ret_1855 = call i64 @__omni_re_impl_re_add_thread(i64 %p2i64_1837, i64 %p2i64_1839, i64 %t64_1840, i64 %t64_1841, i64 %t64_1842, i64 %t64_1843, i64 %t_1845, i64 %p2i64_1847, i64 0, i64 %p2i64_1849, i64 %p2i64_1851, i64 %p2i64_1853, i64 %t64_1854)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_1856 = load i8*, i8** %slice_var_tmp_1816
  store i8* null, i8** %slice_var_tmp_1816
  call void @__omni_slice_destroy(i8* %clean_slice_1856)
  ret i64 %fn_ret_1855
if_merge_102:
  %t64_1857 = load i64, i64* %var_op_1735
  %cond_1858 = icmp eq i64 %t64_1857, 5
  br i1 %cond_1858, label %if_then_105, label %if_merge_105

if_then_105:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_ok_1859
  %t64_1860 = load i64, i64* %param_sp_1699
  %cond_1861 = icmp eq i64 %t64_1860, 0
  br i1 %cond_1861, label %if_then_106, label %if_merge_106

if_then_106:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_ok_1859
  br label %if_merge_106

if_merge_106:
  %t64_1864 = load i64, i64* %var_ok_1859
  %cond_1865 = icmp eq i64 %t64_1864, 0
  br i1 %cond_1865, label %sc_and_rhs_1863, label %sc_and_short_1863

sc_and_short_1863:
  br label %sc_and_merge_1863

sc_and_rhs_1863:
  %t64_1866 = load i64, i64* %param_flags_1701
  %t_1867 = and i64 %t64_1866, 8
  %cond_1868 = icmp ne i64 %t_1867, 0
  br label %sc_and_done_1863

sc_and_done_1863:
  br label %sc_and_merge_1863

sc_and_merge_1863:
  %and_cond_1869 = phi i1 [ false, %sc_and_short_1863 ], [ %cond_1868, %sc_and_done_1863 ]
  br i1 %and_cond_1869, label %sc_and_rhs_1862, label %sc_and_short_1862

sc_and_short_1862:
  br label %sc_and_merge_1862

sc_and_rhs_1862:
  %ptr_ld_1870 = load i8*, i8** %param_text_1695
  %p2i64_1871 = ptrtoint i8* %ptr_ld_1870 to i64
  %t64_1872 = load i64, i64* %param_sp_1699
  %t_1873 = sub i64 %t64_1872, 1
  %fn_ret_1874 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1871, i64 %t_1873, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_1875 = icmp eq i64 %fn_ret_1874, 10
  br label %sc_and_done_1862

sc_and_done_1862:
  br label %sc_and_merge_1862

sc_and_merge_1862:
  %and_cond_1876 = phi i1 [ false, %sc_and_short_1862 ], [ %cond_1875, %sc_and_done_1862 ]
  br i1 %and_cond_1876, label %if_then_107, label %if_merge_107

if_then_107:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_ok_1859
  br label %if_merge_107

if_merge_107:
  %t64_1877 = load i64, i64* %var_ok_1859
  %cond_1878 = icmp eq i64 %t64_1877, 1
  br i1 %cond_1878, label %if_then_108, label %if_merge_108

if_then_108:
  %slice_ptr_1879 = load i8*, i8** %param_re_obj_1692
  %p2i64_1880 = ptrtoint i8* %slice_ptr_1879 to i64
  %ptr_ld_1881 = load i8*, i8** %param_text_1695
  %p2i64_1882 = ptrtoint i8* %ptr_ld_1881 to i64
  %t64_1883 = load i64, i64* %param_tlen_1697
  %t64_1884 = load i64, i64* %param_sp_1699
  %t64_1885 = load i64, i64* %param_flags_1701
  %t64_1886 = load i64, i64* %param_nslots_1703
  %t64_1887 = load i64, i64* %param_pc_1705
  %t_1888 = add i64 %t64_1887, 1
  %slice_ptr_1889 = load i8*, i8** %param_src_slots_1708
  %p2i64_1890 = ptrtoint i8* %slice_ptr_1889 to i64
  %t64_1891 = load i64, i64* %param_src_off_1710
  %slice_ptr_1892 = load i8*, i8** %param_tlist_pc_1713
  %p2i64_1893 = ptrtoint i8* %slice_ptr_1892 to i64
  %slice_ptr_1894 = load i8*, i8** %param_tlist_slots_1716
  %p2i64_1895 = ptrtoint i8* %slice_ptr_1894 to i64
  %slice_ptr_1896 = load i8*, i8** %param_visited_1719
  %p2i64_1897 = ptrtoint i8* %slice_ptr_1896 to i64
  %t64_1898 = load i64, i64* %param_gen_1721
  %fn_ret_1899 = call i64 @__omni_re_impl_re_add_thread(i64 %p2i64_1880, i64 %p2i64_1882, i64 %t64_1883, i64 %t64_1884, i64 %t64_1885, i64 %t64_1886, i64 %t_1888, i64 %p2i64_1890, i64 %t64_1891, i64 %p2i64_1893, i64 %p2i64_1895, i64 %p2i64_1897, i64 %t64_1898)
  ret i64 %fn_ret_1899
if_merge_108:
  ret i64 0
if_merge_105:
  %t64_1900 = load i64, i64* %var_op_1735
  %cond_1901 = icmp eq i64 %t64_1900, 6
  br i1 %cond_1901, label %if_then_109, label %if_merge_109

if_then_109:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_ok_1902
  %t64_1903 = load i64, i64* %param_sp_1699
  %t64_1904 = load i64, i64* %param_tlen_1697
  %cond_1905 = icmp eq i64 %t64_1903, %t64_1904
  br i1 %cond_1905, label %if_then_110, label %if_merge_110

if_then_110:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_ok_1902
  br label %if_merge_110

if_merge_110:
  %t64_1908 = load i64, i64* %var_ok_1902
  %cond_1909 = icmp eq i64 %t64_1908, 0
  br i1 %cond_1909, label %sc_and_rhs_1907, label %sc_and_short_1907

sc_and_short_1907:
  br label %sc_and_merge_1907

sc_and_rhs_1907:
  %t64_1910 = load i64, i64* %param_flags_1701
  %t_1911 = and i64 %t64_1910, 8
  %cond_1912 = icmp ne i64 %t_1911, 0
  br label %sc_and_done_1907

sc_and_done_1907:
  br label %sc_and_merge_1907

sc_and_merge_1907:
  %and_cond_1913 = phi i1 [ false, %sc_and_short_1907 ], [ %cond_1912, %sc_and_done_1907 ]
  br i1 %and_cond_1913, label %sc_and_rhs_1906, label %sc_and_short_1906

sc_and_short_1906:
  br label %sc_and_merge_1906

sc_and_rhs_1906:
  %ptr_ld_1914 = load i8*, i8** %param_text_1695
  %p2i64_1915 = ptrtoint i8* %ptr_ld_1914 to i64
  %t64_1916 = load i64, i64* %param_sp_1699
  %fn_ret_1917 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1915, i64 %t64_1916, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_1918 = icmp eq i64 %fn_ret_1917, 10
  br label %sc_and_done_1906

sc_and_done_1906:
  br label %sc_and_merge_1906

sc_and_merge_1906:
  %and_cond_1919 = phi i1 [ false, %sc_and_short_1906 ], [ %cond_1918, %sc_and_done_1906 ]
  br i1 %and_cond_1919, label %if_then_111, label %if_merge_111

if_then_111:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_ok_1902
  br label %if_merge_111

if_merge_111:
  %t64_1920 = load i64, i64* %var_ok_1902
  %cond_1921 = icmp eq i64 %t64_1920, 1
  br i1 %cond_1921, label %if_then_112, label %if_merge_112

if_then_112:
  %slice_ptr_1922 = load i8*, i8** %param_re_obj_1692
  %p2i64_1923 = ptrtoint i8* %slice_ptr_1922 to i64
  %ptr_ld_1924 = load i8*, i8** %param_text_1695
  %p2i64_1925 = ptrtoint i8* %ptr_ld_1924 to i64
  %t64_1926 = load i64, i64* %param_tlen_1697
  %t64_1927 = load i64, i64* %param_sp_1699
  %t64_1928 = load i64, i64* %param_flags_1701
  %t64_1929 = load i64, i64* %param_nslots_1703
  %t64_1930 = load i64, i64* %param_pc_1705
  %t_1931 = add i64 %t64_1930, 1
  %slice_ptr_1932 = load i8*, i8** %param_src_slots_1708
  %p2i64_1933 = ptrtoint i8* %slice_ptr_1932 to i64
  %t64_1934 = load i64, i64* %param_src_off_1710
  %slice_ptr_1935 = load i8*, i8** %param_tlist_pc_1713
  %p2i64_1936 = ptrtoint i8* %slice_ptr_1935 to i64
  %slice_ptr_1937 = load i8*, i8** %param_tlist_slots_1716
  %p2i64_1938 = ptrtoint i8* %slice_ptr_1937 to i64
  %slice_ptr_1939 = load i8*, i8** %param_visited_1719
  %p2i64_1940 = ptrtoint i8* %slice_ptr_1939 to i64
  %t64_1941 = load i64, i64* %param_gen_1721
  %fn_ret_1942 = call i64 @__omni_re_impl_re_add_thread(i64 %p2i64_1923, i64 %p2i64_1925, i64 %t64_1926, i64 %t64_1927, i64 %t64_1928, i64 %t64_1929, i64 %t_1931, i64 %p2i64_1933, i64 %t64_1934, i64 %p2i64_1936, i64 %p2i64_1938, i64 %p2i64_1940, i64 %t64_1941)
  ret i64 %fn_ret_1942
if_merge_112:
  ret i64 0
if_merge_109:
  %t64_1943 = load i64, i64* %var_op_1735
  %cond_1944 = icmp eq i64 %t64_1943, 11
  br i1 %cond_1944, label %if_then_113, label %if_merge_113

if_then_113:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_prev_w_1945
  %t64_1946 = load i64, i64* %param_sp_1699
  %cond_1947 = icmp sgt i64 %t64_1946, 0
  br i1 %cond_1947, label %if_then_114, label %if_merge_114

if_then_114:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_1948 = load i8*, i8** %param_text_1695
  %p2i64_1949 = ptrtoint i8* %ptr_ld_1948 to i64
  %t64_1950 = load i64, i64* %param_sp_1699
  %t_1951 = sub i64 %t64_1950, 1
  %fn_ret_1952 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1949, i64 %t_1951, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %fn_ret_1953 = call i64 @__omni_re_impl_re_is_word(i64 %fn_ret_1952, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1953, i64* %var_prev_w_1945
  br label %if_merge_114

if_merge_114:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_next_w_1954
  %t64_1955 = load i64, i64* %param_sp_1699
  %t64_1956 = load i64, i64* %param_tlen_1697
  %cond_1957 = icmp slt i64 %t64_1955, %t64_1956
  br i1 %cond_1957, label %if_then_115, label %if_merge_115

if_then_115:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_1958 = load i8*, i8** %param_text_1695
  %p2i64_1959 = ptrtoint i8* %ptr_ld_1958 to i64
  %t64_1960 = load i64, i64* %param_sp_1699
  %fn_ret_1961 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_1959, i64 %t64_1960, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %fn_ret_1962 = call i64 @__omni_re_impl_re_is_word(i64 %fn_ret_1961, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_1962, i64* %var_next_w_1954
  br label %if_merge_115

if_merge_115:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_is_b_1963
  %t64_1964 = load i64, i64* %var_prev_w_1945
  %t64_1965 = load i64, i64* %var_next_w_1954
  %cond_1966 = icmp ne i64 %t64_1964, %t64_1965
  br i1 %cond_1966, label %if_then_116, label %if_merge_116

if_then_116:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_is_b_1963
  br label %if_merge_116

if_merge_116:
  %t64_1969 = load i64, i64* %var_a1_1742
  %cond_1970 = icmp eq i64 %t64_1969, 0
  br i1 %cond_1970, label %sc_and_rhs_1968, label %sc_and_short_1968

sc_and_short_1968:
  br label %sc_and_merge_1968

sc_and_rhs_1968:
  %t64_1971 = load i64, i64* %var_is_b_1963
  %cond_1972 = icmp eq i64 %t64_1971, 1
  br label %sc_and_done_1968

sc_and_done_1968:
  br label %sc_and_merge_1968

sc_and_merge_1968:
  %and_cond_1973 = phi i1 [ false, %sc_and_short_1968 ], [ %cond_1972, %sc_and_done_1968 ]
  br i1 %and_cond_1973, label %sc_or_short_1967, label %sc_or_rhs_1967

sc_or_short_1967:
  br label %sc_or_merge_1967

sc_or_rhs_1967:
  %t64_1975 = load i64, i64* %var_a1_1742
  %cond_1976 = icmp eq i64 %t64_1975, 1
  br i1 %cond_1976, label %sc_and_rhs_1974, label %sc_and_short_1974

sc_and_short_1974:
  br label %sc_and_merge_1974

sc_and_rhs_1974:
  %t64_1977 = load i64, i64* %var_is_b_1963
  %cond_1978 = icmp eq i64 %t64_1977, 0
  br label %sc_and_done_1974

sc_and_done_1974:
  br label %sc_and_merge_1974

sc_and_merge_1974:
  %and_cond_1979 = phi i1 [ false, %sc_and_short_1974 ], [ %cond_1978, %sc_and_done_1974 ]
  br label %sc_or_done_1967

sc_or_done_1967:
  br label %sc_or_merge_1967

sc_or_merge_1967:
  %or_cond_1980 = phi i1 [ true, %sc_or_short_1967 ], [ %and_cond_1979, %sc_or_done_1967 ]
  br i1 %or_cond_1980, label %if_then_117, label %if_merge_117

if_then_117:
  %slice_ptr_1981 = load i8*, i8** %param_re_obj_1692
  %p2i64_1982 = ptrtoint i8* %slice_ptr_1981 to i64
  %ptr_ld_1983 = load i8*, i8** %param_text_1695
  %p2i64_1984 = ptrtoint i8* %ptr_ld_1983 to i64
  %t64_1985 = load i64, i64* %param_tlen_1697
  %t64_1986 = load i64, i64* %param_sp_1699
  %t64_1987 = load i64, i64* %param_flags_1701
  %t64_1988 = load i64, i64* %param_nslots_1703
  %t64_1989 = load i64, i64* %param_pc_1705
  %t_1990 = add i64 %t64_1989, 1
  %slice_ptr_1991 = load i8*, i8** %param_src_slots_1708
  %p2i64_1992 = ptrtoint i8* %slice_ptr_1991 to i64
  %t64_1993 = load i64, i64* %param_src_off_1710
  %slice_ptr_1994 = load i8*, i8** %param_tlist_pc_1713
  %p2i64_1995 = ptrtoint i8* %slice_ptr_1994 to i64
  %slice_ptr_1996 = load i8*, i8** %param_tlist_slots_1716
  %p2i64_1997 = ptrtoint i8* %slice_ptr_1996 to i64
  %slice_ptr_1998 = load i8*, i8** %param_visited_1719
  %p2i64_1999 = ptrtoint i8* %slice_ptr_1998 to i64
  %t64_2000 = load i64, i64* %param_gen_1721
  %fn_ret_2001 = call i64 @__omni_re_impl_re_add_thread(i64 %p2i64_1982, i64 %p2i64_1984, i64 %t64_1985, i64 %t64_1986, i64 %t64_1987, i64 %t64_1988, i64 %t_1990, i64 %p2i64_1992, i64 %t64_1993, i64 %p2i64_1995, i64 %p2i64_1997, i64 %p2i64_1999, i64 %t64_2000)
  ret i64 %fn_ret_2001
if_merge_117:
  ret i64 0
if_merge_113:
  %slice_load_2002 = load i8*, i8** %param_tlist_pc_1713
  %t64_2003 = load i64, i64* %param_pc_1705
  call void @__omni_slice_append_typed(i8* %slice_load_2002, i64 %t64_2003, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_ci_2004
  br label %while_cond_118

while_cond_118:
  %t64_2005 = load i64, i64* %var_ci_2004
  %t64_2006 = load i64, i64* %param_nslots_1703
  %cond_2007 = icmp slt i64 %t64_2005, %t64_2006
  br i1 %cond_2007, label %while_body_118, label %while_exit_118

while_body_118:
  %slice_load_2008 = load i8*, i8** %param_tlist_slots_1716
  %col_ptr_2009 = load i8*, i8** %param_src_slots_1708
  %t64_2010 = load i64, i64* %param_src_off_1710
  %t64_2011 = load i64, i64* %var_ci_2004
  %padd_lp_2012 = inttoptr i64 %t64_2010 to i8*
  %padd_rp_2012 = inttoptr i64 %t64_2011 to i8*
  %padd_lk_2012 = call i64 @__omni_ptr_kind(i8* %padd_lp_2012)
  %padd_rk_2012 = call i64 @__omni_ptr_kind(i8* %padd_rp_2012)
  %padd_sll_2012 = icmp eq i64 %padd_lk_2012, 1
  %padd_slr_2012 = icmp eq i64 %padd_rk_2012, 1
  %padd_bsl_2012 = and i1 %padd_sll_2012, %padd_slr_2012
  br i1 %padd_bsl_2012, label %padd_sl_2012, label %padd_chk_st_2012

padd_sl_2012:
  %padd_ll_2012 = call i64 @__omni_slice_len(i8* %padd_lp_2012)
  %padd_rl_2012 = call i64 @__omni_slice_len(i8* %padd_rp_2012)
  %padd_tl_2012 = add i64 %padd_ll_2012, %padd_rl_2012
  %padd_cap_2012 = add i64 %padd_tl_2012, 4
  %padd_out_sl_2012 = call i8* @__omni_slice_create(i64 %padd_cap_2012)
  store i64 0, i64* %padd_idx_p_2012
  br label %padd_sl_l1_2012

padd_sl_l1_2012:
  %padd_i1_2012 = load i64, i64* %padd_idx_p_2012
  %padd_c1_2012 = icmp slt i64 %padd_i1_2012, %padd_ll_2012
  br i1 %padd_c1_2012, label %padd_sl_b1_2012, label %padd_sl_l2_init_2012

padd_sl_b1_2012:
  %padd_e1_2012 = call i64 @__omni_slice_get(i8* %padd_lp_2012, i64 %padd_i1_2012)
  call void @__omni_slice_append(i8* %padd_out_sl_2012, i64 %padd_e1_2012)
  %padd_n1_2012 = add i64 %padd_i1_2012, 1
  store i64 %padd_n1_2012, i64* %padd_idx_p_2012
  br label %padd_sl_l1_2012

padd_sl_l2_init_2012:
  store i64 0, i64* %padd_idx_p_2012
  br label %padd_sl_l2_2012

padd_sl_l2_2012:
  %padd_i2_2012 = load i64, i64* %padd_idx_p_2012
  %padd_c2_2012 = icmp slt i64 %padd_i2_2012, %padd_rl_2012
  br i1 %padd_c2_2012, label %padd_sl_b2_2012, label %padd_sl_end_2012

padd_sl_b2_2012:
  %padd_e2_2012 = call i64 @__omni_slice_get(i8* %padd_rp_2012, i64 %padd_i2_2012)
  call void @__omni_slice_append(i8* %padd_out_sl_2012, i64 %padd_e2_2012)
  %padd_n2_2012 = add i64 %padd_i2_2012, 1
  store i64 %padd_n2_2012, i64* %padd_idx_p_2012
  br label %padd_sl_l2_2012

padd_sl_end_2012:
  call void @__omni_c_return_ptr(i8* %padd_out_sl_2012)
  %padd_sl64_2012 = ptrtoint i8* %padd_out_sl_2012 to i64
  store i64 %padd_sl64_2012, i64* %padd_res_p_2012
  br label %padd_done_2012

padd_chk_st_2012:
  %padd_stl_2012 = icmp eq i64 %padd_lk_2012, 6
  %padd_str_2012 = icmp eq i64 %padd_rk_2012, 6
  %padd_bst_2012 = and i1 %padd_stl_2012, %padd_str_2012
  br i1 %padd_bst_2012, label %padd_st_2012, label %padd_int_2012

padd_st_2012:
  %padd_sc_2012 = call i8* @__omni_str_concat(i8* %padd_lp_2012, i8* %padd_rp_2012)
  call void @__omni_c_return_ptr(i8* %padd_sc_2012)
  %padd_st64_2012 = ptrtoint i8* %padd_sc_2012 to i64
  store i64 %padd_st64_2012, i64* %padd_res_p_2012
  br label %padd_done_2012

padd_int_2012:
  %padd_iv_2012 = add i64 %t64_2010, %t64_2011
  store i64 %padd_iv_2012, i64* %padd_res_p_2012
  br label %padd_done_2012

padd_done_2012:
  %padd_out_2012 = load i64, i64* %padd_res_p_2012
  %slice_get_2013 = call i64 @__omni_slice_get(i8* %col_ptr_2009, i64 %padd_out_2012)
  call void @__omni_slice_append_typed(i8* %slice_load_2008, i64 %slice_get_2013, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_2014 = load i64, i64* %var_ci_2004
  %t_2015 = add i64 %t64_2014, 1
  store i64 %t_2015, i64* %var_ci_2004
  br label %while_cond_118

while_exit_118:
  ret i64 0
}

define i64 @__omni_re_impl_re_exec(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_re_obj_2018 = alloca i8*
  %param_text_2021 = alloca i8*
  %param_anchored_2023 = alloca i64
  %param_start_pos_2025 = alloca i64
  %var_cw_2028 = alloca i64
  %var_ngroups_2031 = alloca i64
  %var_flags_2034 = alloca i64
  %var_cls_base_2037 = alloca i64
  %var_n_insts_2041 = alloca i64
  %var_nslots_2044 = alloca i64
  %var_tlen_2047 = alloca i64
  %var_icase_2050 = alloca i64
  %var_dotall_2053 = alloca i64
  %slice_var_visited_2054 = alloca i8*
  %var_vi_2056 = alloca i64
  %slice_var_init_slots_2063 = alloca i8*
  %var_si_2065 = alloca i64
  %slice_var_best_slots_2072 = alloca i8*
  %var_bi_2074 = alloca i64
  %slice_var_clist_pc_2081 = alloca i8*
  %slice_var_clist_slots_2083 = alloca i8*
  %slice_var_nlist_pc_2085 = alloca i8*
  %slice_var_nlist_slots_2087 = alloca i8*
  %var_gen_2089 = alloca i64
  %var_has_match_2090 = alloca i64
  %var_sp_2092 = alloca i64
  %dynm_res_2132 = alloca i64
  %dynm_res_2138 = alloca i64
  %var_ch_2140 = alloca i64
  %var_ti_2148 = alloca i64
  %var_tcnt_2151 = alloca i64
  %var_pc_2158 = alloca i64
  %var_soff_2162 = alloca i64
  %var_op_2168 = alloca i64
  %var_a1_2175 = alloca i64
  %var_ki_2178 = alloca i64
  %padd_res_p_2186 = alloca i64
  %padd_idx_p_2186 = alloca i64
  %var_matched_2194 = alloca i64
  %dynm_res_2270 = alloca i64
  %dynm_res_2276 = alloca i64
  %var_ni_2278 = alloca i64
  %var_ncnt_2281 = alloca i64
  %var_ns_i_2291 = alloca i64
  %var_ns_cnt_2294 = alloca i64
  %slice_var_m_out_2318 = alloca i8*
  %var_mi_2325 = alloca i64
  store i8* null, i8** %param_re_obj_2018
  store i8* null, i8** %param_text_2021
  store i8* null, i8** %slice_var_visited_2054
  store i8* null, i8** %slice_var_init_slots_2063
  store i8* null, i8** %slice_var_best_slots_2072
  store i8* null, i8** %slice_var_clist_pc_2081
  store i8* null, i8** %slice_var_clist_slots_2083
  store i8* null, i8** %slice_var_nlist_pc_2085
  store i8* null, i8** %slice_var_nlist_slots_2087
  store i8* null, i8** %slice_var_m_out_2318
  %param_unset_re_obj_2016 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_re_obj_2016 = select i1 %param_unset_re_obj_2016, i64 0, i64 %arg0
  %ptr_cast_re_obj_2017 = inttoptr i64 %param_dsel_re_obj_2016 to i8*
  store i8* %ptr_cast_re_obj_2017, i8** %param_re_obj_2018
  %param_unset_text_2019 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_text_2019 = select i1 %param_unset_text_2019, i64 0, i64 %arg1
  %param_strp_text_2020 = inttoptr i64 %param_dsel_text_2019 to i8*
  store i8* %param_strp_text_2020, i8** %param_text_2021
  %param_unset_anchored_2022 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_anchored_2022 = select i1 %param_unset_anchored_2022, i64 0, i64 %arg2
  store i64 %param_dsel_anchored_2022, i64* %param_anchored_2023
  %param_unset_start_pos_2024 = icmp eq i64 %arg3, -581005069656919554
  %param_dsel_start_pos_2024 = select i1 %param_unset_start_pos_2024, i64 0, i64 %arg3
  store i64 %param_dsel_start_pos_2024, i64* %param_start_pos_2025
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2026 = load i8*, i8** %param_re_obj_2018
  %slice_get_2027 = call i64 @__omni_slice_get(i8* %col_ptr_2026, i64 0)
  store i64 %slice_get_2027, i64* %var_cw_2028
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2029 = load i8*, i8** %param_re_obj_2018
  %slice_get_2030 = call i64 @__omni_slice_get(i8* %col_ptr_2029, i64 1)
  store i64 %slice_get_2030, i64* %var_ngroups_2031
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2032 = load i8*, i8** %param_re_obj_2018
  %slice_get_2033 = call i64 @__omni_slice_get(i8* %col_ptr_2032, i64 2)
  store i64 %slice_get_2033, i64* %var_flags_2034
  call void @__omni_c_return_ptr(i8* null)
  %t64_2035 = load i64, i64* %var_cw_2028
  %t_2036 = add i64 3, %t64_2035
  store i64 %t_2036, i64* %var_cls_base_2037
  call void @__omni_c_return_ptr(i8* null)
  %t64_2038 = load i64, i64* %var_cw_2028
  %div_zero_2040 = icmp eq i64 3, 0
  br i1 %div_zero_2040, label %div_throw_2040, label %div_ok_2040

div_throw_2040:
  %zde_ty_2040 = getelementptr inbounds [18 x i8], [18 x i8]* @.str.re_2, i64 0, i64 0
  %zde_msg_2040 = getelementptr inbounds [17 x i8], [17 x i8]* @.str.re_3, i64 0, i64 0
  call void @__omni_throw(i64 1, i8* %zde_ty_2040, i8* %zde_msg_2040)
  unreachable

div_ok_2040:
  %div_res_2040 = sdiv i64 %t64_2038, 3
  store i64 %div_res_2040, i64* %var_n_insts_2041
  call void @__omni_c_return_ptr(i8* null)
  %t64_2042 = load i64, i64* %var_ngroups_2031
  %t_2043 = mul i64 %t64_2042, 2
  store i64 %t_2043, i64* %var_nslots_2044
  call void @__omni_c_return_ptr(i8* null)
  %var_str_ptr_2045 = load i8*, i8** %param_text_2021
  %str_len_2046 = call i64 @__omni_str_len(i8* %var_str_ptr_2045)
  store i64 %str_len_2046, i64* %var_tlen_2047
  call void @__omni_c_return_ptr(i8* null)
  %t64_2048 = load i64, i64* %var_flags_2034
  %t_2049 = and i64 %t64_2048, 2
  store i64 %t_2049, i64* %var_icase_2050
  call void @__omni_c_return_ptr(i8* null)
  %t64_2051 = load i64, i64* %var_flags_2034
  %t_2052 = and i64 %t64_2051, 16
  store i64 %t_2052, i64* %var_dotall_2053
  %slice_init_2055 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_2055, i8** %slice_var_visited_2054
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_vi_2056
  br label %while_cond_119

while_cond_119:
  %t64_2057 = load i64, i64* %var_vi_2056
  %t64_2058 = load i64, i64* %var_n_insts_2041
  %cond_2059 = icmp slt i64 %t64_2057, %t64_2058
  br i1 %cond_2059, label %while_body_119, label %while_exit_119

while_body_119:
  %slice_load_2060 = load i8*, i8** %slice_var_visited_2054
  call void @__omni_slice_append_typed(i8* %slice_load_2060, i64 0, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_2061 = load i64, i64* %var_vi_2056
  %t_2062 = add i64 %t64_2061, 1
  store i64 %t_2062, i64* %var_vi_2056
  br label %while_cond_119

while_exit_119:
  %slice_init_2064 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_2064, i8** %slice_var_init_slots_2063
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_si_2065
  br label %while_cond_120

while_cond_120:
  %t64_2066 = load i64, i64* %var_si_2065
  %t64_2067 = load i64, i64* %var_nslots_2044
  %cond_2068 = icmp slt i64 %t64_2066, %t64_2067
  br i1 %cond_2068, label %while_body_120, label %while_exit_120

while_body_120:
  %slice_load_2069 = load i8*, i8** %slice_var_init_slots_2063
  call void @__omni_slice_append_typed(i8* %slice_load_2069, i64 -1, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_2070 = load i64, i64* %var_si_2065
  %t_2071 = add i64 %t64_2070, 1
  store i64 %t_2071, i64* %var_si_2065
  br label %while_cond_120

while_exit_120:
  %slice_init_2073 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_2073, i8** %slice_var_best_slots_2072
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_bi_2074
  br label %while_cond_121

while_cond_121:
  %t64_2075 = load i64, i64* %var_bi_2074
  %t64_2076 = load i64, i64* %var_nslots_2044
  %cond_2077 = icmp slt i64 %t64_2075, %t64_2076
  br i1 %cond_2077, label %while_body_121, label %while_exit_121

while_body_121:
  %slice_load_2078 = load i8*, i8** %slice_var_best_slots_2072
  call void @__omni_slice_append_typed(i8* %slice_load_2078, i64 -1, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_2079 = load i64, i64* %var_bi_2074
  %t_2080 = add i64 %t64_2079, 1
  store i64 %t_2080, i64* %var_bi_2074
  br label %while_cond_121

while_exit_121:
  %slice_init_2082 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_2082, i8** %slice_var_clist_pc_2081
  %slice_init_2084 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_2084, i8** %slice_var_clist_slots_2083
  %slice_init_2086 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_2086, i8** %slice_var_nlist_pc_2085
  %slice_init_2088 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_2088, i8** %slice_var_nlist_slots_2087
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_gen_2089
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_has_match_2090
  call void @__omni_c_return_ptr(i8* null)
  %t64_2091 = load i64, i64* %param_start_pos_2025
  store i64 %t64_2091, i64* %var_sp_2092
  br label %while_cond_122

while_cond_122:
  %t64_2093 = load i64, i64* %var_sp_2092
  %t64_2094 = load i64, i64* %var_tlen_2047
  %cond_2095 = icmp sle i64 %t64_2093, %t64_2094
  br i1 %cond_2095, label %while_body_122, label %while_exit_122

while_body_122:
  %t64_2096 = load i64, i64* %var_has_match_2090
  %cond_2097 = icmp eq i64 %t64_2096, 0
  br i1 %cond_2097, label %if_then_123, label %if_merge_123

if_then_123:
  %t64_2099 = load i64, i64* %param_anchored_2023
  %cond_2100 = icmp eq i64 %t64_2099, 0
  br i1 %cond_2100, label %sc_or_short_2098, label %sc_or_rhs_2098

sc_or_short_2098:
  br label %sc_or_merge_2098

sc_or_rhs_2098:
  %t64_2101 = load i64, i64* %var_sp_2092
  %t64_2102 = load i64, i64* %param_start_pos_2025
  %cond_2103 = icmp eq i64 %t64_2101, %t64_2102
  br label %sc_or_done_2098

sc_or_done_2098:
  br label %sc_or_merge_2098

sc_or_merge_2098:
  %or_cond_2104 = phi i1 [ true, %sc_or_short_2098 ], [ %cond_2103, %sc_or_done_2098 ]
  br i1 %or_cond_2104, label %if_then_124, label %if_merge_124

if_then_124:
  %slice_ptr_2105 = load i8*, i8** %param_re_obj_2018
  %p2i64_2106 = ptrtoint i8* %slice_ptr_2105 to i64
  %ptr_ld_2107 = load i8*, i8** %param_text_2021
  %p2i64_2108 = ptrtoint i8* %ptr_ld_2107 to i64
  %t64_2109 = load i64, i64* %var_tlen_2047
  %t64_2110 = load i64, i64* %var_sp_2092
  %t64_2111 = load i64, i64* %var_flags_2034
  %t64_2112 = load i64, i64* %var_nslots_2044
  %slice_ptr_2113 = load i8*, i8** %slice_var_init_slots_2063
  %p2i64_2114 = ptrtoint i8* %slice_ptr_2113 to i64
  %slice_ptr_2115 = load i8*, i8** %slice_var_clist_pc_2081
  %p2i64_2116 = ptrtoint i8* %slice_ptr_2115 to i64
  %slice_ptr_2117 = load i8*, i8** %slice_var_clist_slots_2083
  %p2i64_2118 = ptrtoint i8* %slice_ptr_2117 to i64
  %slice_ptr_2119 = load i8*, i8** %slice_var_visited_2054
  %p2i64_2120 = ptrtoint i8* %slice_ptr_2119 to i64
  %t64_2121 = load i64, i64* %var_gen_2089
  %fn_ret_2122 = call i64 @__omni_re_impl_re_add_thread(i64 %p2i64_2106, i64 %p2i64_2108, i64 %t64_2109, i64 %t64_2110, i64 %t64_2111, i64 %t64_2112, i64 0, i64 %p2i64_2114, i64 0, i64 %p2i64_2116, i64 %p2i64_2118, i64 %p2i64_2120, i64 %t64_2121)
  br label %if_merge_124

if_merge_124:
  br label %if_merge_123

if_merge_123:
  %col_ptr_2123 = load i8*, i8** %slice_var_clist_pc_2081
  %len_res_2124 = call i64 @__omni_slice_len(i8* %col_ptr_2123)
  %cond_2125 = icmp eq i64 %len_res_2124, 0
  br i1 %cond_2125, label %if_then_125, label %if_merge_125

if_then_125:
  br label %while_exit_122
if_merge_125:
  call void @__omni_c_return_ptr(i8* null)
  %t64_2126 = load i64, i64* %var_gen_2089
  %t_2127 = add i64 %t64_2126, 1
  store i64 %t_2127, i64* %var_gen_2089
  br label %while_cond_126

while_cond_126:
  %col_ptr_2128 = load i8*, i8** %slice_var_nlist_pc_2085
  %len_res_2129 = call i64 @__omni_slice_len(i8* %col_ptr_2128)
  %cond_2130 = icmp sgt i64 %len_res_2129, 0
  br i1 %cond_2130, label %while_body_126, label %while_exit_126

while_body_126:
  %raw_i8_inst_2131 = load i8*, i8** %slice_var_nlist_pc_2085
  store i64 0, i64* %dynm_res_2132
  %dynm_pk_2132 = call i64 @__omni_ptr_kind(i8* %raw_i8_inst_2131)
  %dynm_ismp_2132 = icmp eq i64 %dynm_pk_2132, 2
  br i1 %dynm_ismp_2132, label %dynm_mp_2132, label %dynm_chk_sl_2132

dynm_mp_2132:
  br label %dynm_done_2132

dynm_chk_sl_2132:
  %dynm_issl_2132 = icmp eq i64 %dynm_pk_2132, 1
  br i1 %dynm_issl_2132, label %dynm_sl_2132, label %dynm_chk_str_2132

dynm_sl_2132:
  %dynm_spop_2133 = call i64 @__omni_slice_pop(i8* %raw_i8_inst_2131)
  store i64 %dynm_spop_2133, i64* %dynm_res_2132
  br label %dynm_done_2132

dynm_chk_str_2132:
  br label %dynm_done_2132

dynm_done_2132:
  %dynm_out_2132 = load i64, i64* %dynm_res_2132
  br label %while_cond_126

while_exit_126:
  br label %while_cond_127

while_cond_127:
  %col_ptr_2134 = load i8*, i8** %slice_var_nlist_slots_2087
  %len_res_2135 = call i64 @__omni_slice_len(i8* %col_ptr_2134)
  %cond_2136 = icmp sgt i64 %len_res_2135, 0
  br i1 %cond_2136, label %while_body_127, label %while_exit_127

while_body_127:
  %raw_i8_inst_2137 = load i8*, i8** %slice_var_nlist_slots_2087
  store i64 0, i64* %dynm_res_2138
  %dynm_pk_2138 = call i64 @__omni_ptr_kind(i8* %raw_i8_inst_2137)
  %dynm_ismp_2138 = icmp eq i64 %dynm_pk_2138, 2
  br i1 %dynm_ismp_2138, label %dynm_mp_2138, label %dynm_chk_sl_2138

dynm_mp_2138:
  br label %dynm_done_2138

dynm_chk_sl_2138:
  %dynm_issl_2138 = icmp eq i64 %dynm_pk_2138, 1
  br i1 %dynm_issl_2138, label %dynm_sl_2138, label %dynm_chk_str_2138

dynm_sl_2138:
  %dynm_spop_2139 = call i64 @__omni_slice_pop(i8* %raw_i8_inst_2137)
  store i64 %dynm_spop_2139, i64* %dynm_res_2138
  br label %dynm_done_2138

dynm_chk_str_2138:
  br label %dynm_done_2138

dynm_done_2138:
  %dynm_out_2138 = load i64, i64* %dynm_res_2138
  br label %while_cond_127

while_exit_127:
  call void @__omni_c_return_ptr(i8* null)
  store i64 -1, i64* %var_ch_2140
  %t64_2141 = load i64, i64* %var_sp_2092
  %t64_2142 = load i64, i64* %var_tlen_2047
  %cond_2143 = icmp slt i64 %t64_2141, %t64_2142
  br i1 %cond_2143, label %if_then_128, label %if_merge_128

if_then_128:
  call void @__omni_c_return_ptr(i8* null)
  %ptr_ld_2144 = load i8*, i8** %param_text_2021
  %p2i64_2145 = ptrtoint i8* %ptr_ld_2144 to i64
  %t64_2146 = load i64, i64* %var_sp_2092
  %fn_ret_2147 = call i64 @__omni_re_impl_re_byte_at(i64 %p2i64_2145, i64 %t64_2146, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_2147, i64* %var_ch_2140
  br label %if_merge_128

if_merge_128:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_ti_2148
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2149 = load i8*, i8** %slice_var_clist_pc_2081
  %len_res_2150 = call i64 @__omni_slice_len(i8* %col_ptr_2149)
  store i64 %len_res_2150, i64* %var_tcnt_2151
  br label %while_cond_129

while_cond_129:
  %t64_2152 = load i64, i64* %var_ti_2148
  %t64_2153 = load i64, i64* %var_tcnt_2151
  %cond_2154 = icmp slt i64 %t64_2152, %t64_2153
  br i1 %cond_2154, label %while_body_129, label %while_exit_129

while_body_129:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2155 = load i8*, i8** %slice_var_clist_pc_2081
  %t64_2156 = load i64, i64* %var_ti_2148
  %slice_get_2157 = call i64 @__omni_slice_get(i8* %col_ptr_2155, i64 %t64_2156)
  store i64 %slice_get_2157, i64* %var_pc_2158
  call void @__omni_c_return_ptr(i8* null)
  %t64_2159 = load i64, i64* %var_ti_2148
  %t64_2160 = load i64, i64* %var_nslots_2044
  %t_2161 = mul i64 %t64_2159, %t64_2160
  store i64 %t_2161, i64* %var_soff_2162
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2163 = load i8*, i8** %param_re_obj_2018
  %t64_2164 = load i64, i64* %var_pc_2158
  %t_2165 = mul i64 %t64_2164, 3
  %t_2166 = add i64 3, %t_2165
  %slice_get_2167 = call i64 @__omni_slice_get(i8* %col_ptr_2163, i64 %t_2166)
  store i64 %slice_get_2167, i64* %var_op_2168
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2169 = load i8*, i8** %param_re_obj_2018
  %t64_2170 = load i64, i64* %var_pc_2158
  %t_2171 = mul i64 %t64_2170, 3
  %t_2172 = add i64 3, %t_2171
  %t_2173 = add i64 %t_2172, 1
  %slice_get_2174 = call i64 @__omni_slice_get(i8* %col_ptr_2169, i64 %t_2173)
  store i64 %slice_get_2174, i64* %var_a1_2175
  %t64_2176 = load i64, i64* %var_op_2168
  %cond_2177 = icmp eq i64 %t64_2176, 10
  br i1 %cond_2177, label %if_then_130, label %if_merge_130

if_then_130:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_ki_2178
  br label %while_cond_131

while_cond_131:
  %t64_2179 = load i64, i64* %var_ki_2178
  %t64_2180 = load i64, i64* %var_nslots_2044
  %cond_2181 = icmp slt i64 %t64_2179, %t64_2180
  br i1 %cond_2181, label %while_body_131, label %while_exit_131

while_body_131:
  %col_load_2182 = load i8*, i8** %slice_var_best_slots_2072
  %col_ptr_2183 = load i8*, i8** %slice_var_clist_slots_2083
  %t64_2184 = load i64, i64* %var_soff_2162
  %t64_2185 = load i64, i64* %var_ki_2178
  %padd_lp_2186 = inttoptr i64 %t64_2184 to i8*
  %padd_rp_2186 = inttoptr i64 %t64_2185 to i8*
  %padd_lk_2186 = call i64 @__omni_ptr_kind(i8* %padd_lp_2186)
  %padd_rk_2186 = call i64 @__omni_ptr_kind(i8* %padd_rp_2186)
  %padd_sll_2186 = icmp eq i64 %padd_lk_2186, 1
  %padd_slr_2186 = icmp eq i64 %padd_rk_2186, 1
  %padd_bsl_2186 = and i1 %padd_sll_2186, %padd_slr_2186
  br i1 %padd_bsl_2186, label %padd_sl_2186, label %padd_chk_st_2186

padd_sl_2186:
  %padd_ll_2186 = call i64 @__omni_slice_len(i8* %padd_lp_2186)
  %padd_rl_2186 = call i64 @__omni_slice_len(i8* %padd_rp_2186)
  %padd_tl_2186 = add i64 %padd_ll_2186, %padd_rl_2186
  %padd_cap_2186 = add i64 %padd_tl_2186, 4
  %padd_out_sl_2186 = call i8* @__omni_slice_create(i64 %padd_cap_2186)
  store i64 0, i64* %padd_idx_p_2186
  br label %padd_sl_l1_2186

padd_sl_l1_2186:
  %padd_i1_2186 = load i64, i64* %padd_idx_p_2186
  %padd_c1_2186 = icmp slt i64 %padd_i1_2186, %padd_ll_2186
  br i1 %padd_c1_2186, label %padd_sl_b1_2186, label %padd_sl_l2_init_2186

padd_sl_b1_2186:
  %padd_e1_2186 = call i64 @__omni_slice_get(i8* %padd_lp_2186, i64 %padd_i1_2186)
  call void @__omni_slice_append(i8* %padd_out_sl_2186, i64 %padd_e1_2186)
  %padd_n1_2186 = add i64 %padd_i1_2186, 1
  store i64 %padd_n1_2186, i64* %padd_idx_p_2186
  br label %padd_sl_l1_2186

padd_sl_l2_init_2186:
  store i64 0, i64* %padd_idx_p_2186
  br label %padd_sl_l2_2186

padd_sl_l2_2186:
  %padd_i2_2186 = load i64, i64* %padd_idx_p_2186
  %padd_c2_2186 = icmp slt i64 %padd_i2_2186, %padd_rl_2186
  br i1 %padd_c2_2186, label %padd_sl_b2_2186, label %padd_sl_end_2186

padd_sl_b2_2186:
  %padd_e2_2186 = call i64 @__omni_slice_get(i8* %padd_rp_2186, i64 %padd_i2_2186)
  call void @__omni_slice_append(i8* %padd_out_sl_2186, i64 %padd_e2_2186)
  %padd_n2_2186 = add i64 %padd_i2_2186, 1
  store i64 %padd_n2_2186, i64* %padd_idx_p_2186
  br label %padd_sl_l2_2186

padd_sl_end_2186:
  call void @__omni_c_return_ptr(i8* %padd_out_sl_2186)
  %padd_sl64_2186 = ptrtoint i8* %padd_out_sl_2186 to i64
  store i64 %padd_sl64_2186, i64* %padd_res_p_2186
  br label %padd_done_2186

padd_chk_st_2186:
  %padd_stl_2186 = icmp eq i64 %padd_lk_2186, 6
  %padd_str_2186 = icmp eq i64 %padd_rk_2186, 6
  %padd_bst_2186 = and i1 %padd_stl_2186, %padd_str_2186
  br i1 %padd_bst_2186, label %padd_st_2186, label %padd_int_2186

padd_st_2186:
  %padd_sc_2186 = call i8* @__omni_str_concat(i8* %padd_lp_2186, i8* %padd_rp_2186)
  call void @__omni_c_return_ptr(i8* %padd_sc_2186)
  %padd_st64_2186 = ptrtoint i8* %padd_sc_2186 to i64
  store i64 %padd_st64_2186, i64* %padd_res_p_2186
  br label %padd_done_2186

padd_int_2186:
  %padd_iv_2186 = add i64 %t64_2184, %t64_2185
  store i64 %padd_iv_2186, i64* %padd_res_p_2186
  br label %padd_done_2186

padd_done_2186:
  %padd_out_2186 = load i64, i64* %padd_res_p_2186
  %slice_get_2187 = call i64 @__omni_slice_get(i8* %col_ptr_2183, i64 %padd_out_2186)
  %t64_2188 = load i64, i64* %var_ki_2178
  call void @__omni_slice_set(i8* %col_load_2182, i64 %t64_2188, i64 %slice_get_2187)
  call void @__omni_c_return_ptr(i8* null)
  %t64_2189 = load i64, i64* %var_ki_2178
  %t_2190 = add i64 %t64_2189, 1
  store i64 %t_2190, i64* %var_ki_2178
  br label %while_cond_131

while_exit_131:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_has_match_2090
  br label %while_exit_129
if_merge_130:
  %t64_2191 = load i64, i64* %var_sp_2092
  %t64_2192 = load i64, i64* %var_tlen_2047
  %cond_2193 = icmp slt i64 %t64_2191, %t64_2192
  br i1 %cond_2193, label %if_then_132, label %if_merge_132

if_then_132:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_matched_2194
  %t64_2195 = load i64, i64* %var_op_2168
  %cond_2196 = icmp eq i64 %t64_2195, 1
  br i1 %cond_2196, label %if_then_133, label %if_merge_133

if_then_133:
  %t64_2197 = load i64, i64* %var_ch_2140
  %t64_2198 = load i64, i64* %var_a1_2175
  %cond_2199 = icmp eq i64 %t64_2197, %t64_2198
  br i1 %cond_2199, label %if_then_134, label %if_merge_134

if_then_134:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_matched_2194
  br label %if_merge_134

if_merge_134:
  %t64_2202 = load i64, i64* %var_matched_2194
  %cond_2203 = icmp eq i64 %t64_2202, 0
  br i1 %cond_2203, label %sc_and_rhs_2201, label %sc_and_short_2201

sc_and_short_2201:
  br label %sc_and_merge_2201

sc_and_rhs_2201:
  %t64_2204 = load i64, i64* %var_icase_2050
  %cond_2205 = icmp ne i64 %t64_2204, 0
  br label %sc_and_done_2201

sc_and_done_2201:
  br label %sc_and_merge_2201

sc_and_merge_2201:
  %and_cond_2206 = phi i1 [ false, %sc_and_short_2201 ], [ %cond_2205, %sc_and_done_2201 ]
  br i1 %and_cond_2206, label %sc_and_rhs_2200, label %sc_and_short_2200

sc_and_short_2200:
  br label %sc_and_merge_2200

sc_and_rhs_2200:
  %t64_2207 = load i64, i64* %var_ch_2140
  %fn_ret_2208 = call i64 @__omni_re_impl_re_to_lower(i64 %t64_2207, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %t64_2209 = load i64, i64* %var_a1_2175
  %fn_ret_2210 = call i64 @__omni_re_impl_re_to_lower(i64 %t64_2209, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %cond_2211 = icmp eq i64 %fn_ret_2208, %fn_ret_2210
  br label %sc_and_done_2200

sc_and_done_2200:
  br label %sc_and_merge_2200

sc_and_merge_2200:
  %and_cond_2212 = phi i1 [ false, %sc_and_short_2200 ], [ %cond_2211, %sc_and_done_2200 ]
  br i1 %and_cond_2212, label %if_then_135, label %if_merge_135

if_then_135:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_matched_2194
  br label %if_merge_135

if_merge_135:
  br label %if_merge_133

if_merge_133:
  %t64_2213 = load i64, i64* %var_op_2168
  %cond_2214 = icmp eq i64 %t64_2213, 2
  br i1 %cond_2214, label %if_then_136, label %if_merge_136

if_then_136:
  %t64_2216 = load i64, i64* %var_dotall_2053
  %cond_2217 = icmp ne i64 %t64_2216, 0
  br i1 %cond_2217, label %sc_or_short_2215, label %sc_or_rhs_2215

sc_or_short_2215:
  br label %sc_or_merge_2215

sc_or_rhs_2215:
  %t64_2218 = load i64, i64* %var_ch_2140
  %cond_2219 = icmp ne i64 %t64_2218, 10
  br label %sc_or_done_2215

sc_or_done_2215:
  br label %sc_or_merge_2215

sc_or_merge_2215:
  %or_cond_2220 = phi i1 [ true, %sc_or_short_2215 ], [ %cond_2219, %sc_or_done_2215 ]
  br i1 %or_cond_2220, label %if_then_137, label %if_merge_137

if_then_137:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_matched_2194
  br label %if_merge_137

if_merge_137:
  br label %if_merge_136

if_merge_136:
  %t64_2221 = load i64, i64* %var_op_2168
  %cond_2222 = icmp eq i64 %t64_2221, 3
  br i1 %cond_2222, label %if_then_138, label %if_merge_138

if_then_138:
  call void @__omni_c_return_ptr(i8* null)
  %slice_ptr_2223 = load i8*, i8** %param_re_obj_2018
  %p2i64_2224 = ptrtoint i8* %slice_ptr_2223 to i64
  %t64_2225 = load i64, i64* %var_cls_base_2037
  %t64_2226 = load i64, i64* %var_a1_2175
  %t64_2227 = load i64, i64* %var_ch_2140
  %t64_2228 = load i64, i64* %var_icase_2050
  %fn_ret_2229 = call i64 @__omni_re_impl_re_match_class(i64 %p2i64_2224, i64 %t64_2225, i64 %t64_2226, i64 %t64_2227, i64 %t64_2228, i64 -581005069656919554)
  store i64 %fn_ret_2229, i64* %var_matched_2194
  br label %if_merge_138

if_merge_138:
  %t64_2230 = load i64, i64* %var_op_2168
  %cond_2231 = icmp eq i64 %t64_2230, 4
  br i1 %cond_2231, label %if_then_139, label %if_merge_139

if_then_139:
  %slice_ptr_2232 = load i8*, i8** %param_re_obj_2018
  %p2i64_2233 = ptrtoint i8* %slice_ptr_2232 to i64
  %t64_2234 = load i64, i64* %var_cls_base_2037
  %t64_2235 = load i64, i64* %var_a1_2175
  %t64_2236 = load i64, i64* %var_ch_2140
  %t64_2237 = load i64, i64* %var_icase_2050
  %fn_ret_2238 = call i64 @__omni_re_impl_re_match_class(i64 %p2i64_2233, i64 %t64_2234, i64 %t64_2235, i64 %t64_2236, i64 %t64_2237, i64 -581005069656919554)
  %cond_2239 = icmp eq i64 %fn_ret_2238, 0
  br i1 %cond_2239, label %if_then_140, label %if_merge_140

if_then_140:
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_matched_2194
  br label %if_merge_140

if_merge_140:
  br label %if_merge_139

if_merge_139:
  %t64_2240 = load i64, i64* %var_matched_2194
  %cond_2241 = icmp eq i64 %t64_2240, 1
  br i1 %cond_2241, label %if_then_141, label %if_merge_141

if_then_141:
  %slice_ptr_2242 = load i8*, i8** %param_re_obj_2018
  %p2i64_2243 = ptrtoint i8* %slice_ptr_2242 to i64
  %ptr_ld_2244 = load i8*, i8** %param_text_2021
  %p2i64_2245 = ptrtoint i8* %ptr_ld_2244 to i64
  %t64_2246 = load i64, i64* %var_tlen_2047
  %t64_2247 = load i64, i64* %var_sp_2092
  %t_2248 = add i64 %t64_2247, 1
  %t64_2249 = load i64, i64* %var_flags_2034
  %t64_2250 = load i64, i64* %var_nslots_2044
  %t64_2251 = load i64, i64* %var_pc_2158
  %t_2252 = add i64 %t64_2251, 1
  %slice_ptr_2253 = load i8*, i8** %slice_var_clist_slots_2083
  %p2i64_2254 = ptrtoint i8* %slice_ptr_2253 to i64
  %t64_2255 = load i64, i64* %var_soff_2162
  %slice_ptr_2256 = load i8*, i8** %slice_var_nlist_pc_2085
  %p2i64_2257 = ptrtoint i8* %slice_ptr_2256 to i64
  %slice_ptr_2258 = load i8*, i8** %slice_var_nlist_slots_2087
  %p2i64_2259 = ptrtoint i8* %slice_ptr_2258 to i64
  %slice_ptr_2260 = load i8*, i8** %slice_var_visited_2054
  %p2i64_2261 = ptrtoint i8* %slice_ptr_2260 to i64
  %t64_2262 = load i64, i64* %var_gen_2089
  %fn_ret_2263 = call i64 @__omni_re_impl_re_add_thread(i64 %p2i64_2243, i64 %p2i64_2245, i64 %t64_2246, i64 %t_2248, i64 %t64_2249, i64 %t64_2250, i64 %t_2252, i64 %p2i64_2254, i64 %t64_2255, i64 %p2i64_2257, i64 %p2i64_2259, i64 %p2i64_2261, i64 %t64_2262)
  br label %if_merge_141

if_merge_141:
  br label %if_merge_132

if_merge_132:
  call void @__omni_c_return_ptr(i8* null)
  %t64_2264 = load i64, i64* %var_ti_2148
  %t_2265 = add i64 %t64_2264, 1
  store i64 %t_2265, i64* %var_ti_2148
  br label %while_cond_129

while_exit_129:
  br label %while_cond_142

while_cond_142:
  %col_ptr_2266 = load i8*, i8** %slice_var_clist_pc_2081
  %len_res_2267 = call i64 @__omni_slice_len(i8* %col_ptr_2266)
  %cond_2268 = icmp sgt i64 %len_res_2267, 0
  br i1 %cond_2268, label %while_body_142, label %while_exit_142

while_body_142:
  %raw_i8_inst_2269 = load i8*, i8** %slice_var_clist_pc_2081
  store i64 0, i64* %dynm_res_2270
  %dynm_pk_2270 = call i64 @__omni_ptr_kind(i8* %raw_i8_inst_2269)
  %dynm_ismp_2270 = icmp eq i64 %dynm_pk_2270, 2
  br i1 %dynm_ismp_2270, label %dynm_mp_2270, label %dynm_chk_sl_2270

dynm_mp_2270:
  br label %dynm_done_2270

dynm_chk_sl_2270:
  %dynm_issl_2270 = icmp eq i64 %dynm_pk_2270, 1
  br i1 %dynm_issl_2270, label %dynm_sl_2270, label %dynm_chk_str_2270

dynm_sl_2270:
  %dynm_spop_2271 = call i64 @__omni_slice_pop(i8* %raw_i8_inst_2269)
  store i64 %dynm_spop_2271, i64* %dynm_res_2270
  br label %dynm_done_2270

dynm_chk_str_2270:
  br label %dynm_done_2270

dynm_done_2270:
  %dynm_out_2270 = load i64, i64* %dynm_res_2270
  br label %while_cond_142

while_exit_142:
  br label %while_cond_143

while_cond_143:
  %col_ptr_2272 = load i8*, i8** %slice_var_clist_slots_2083
  %len_res_2273 = call i64 @__omni_slice_len(i8* %col_ptr_2272)
  %cond_2274 = icmp sgt i64 %len_res_2273, 0
  br i1 %cond_2274, label %while_body_143, label %while_exit_143

while_body_143:
  %raw_i8_inst_2275 = load i8*, i8** %slice_var_clist_slots_2083
  store i64 0, i64* %dynm_res_2276
  %dynm_pk_2276 = call i64 @__omni_ptr_kind(i8* %raw_i8_inst_2275)
  %dynm_ismp_2276 = icmp eq i64 %dynm_pk_2276, 2
  br i1 %dynm_ismp_2276, label %dynm_mp_2276, label %dynm_chk_sl_2276

dynm_mp_2276:
  br label %dynm_done_2276

dynm_chk_sl_2276:
  %dynm_issl_2276 = icmp eq i64 %dynm_pk_2276, 1
  br i1 %dynm_issl_2276, label %dynm_sl_2276, label %dynm_chk_str_2276

dynm_sl_2276:
  %dynm_spop_2277 = call i64 @__omni_slice_pop(i8* %raw_i8_inst_2275)
  store i64 %dynm_spop_2277, i64* %dynm_res_2276
  br label %dynm_done_2276

dynm_chk_str_2276:
  br label %dynm_done_2276

dynm_done_2276:
  %dynm_out_2276 = load i64, i64* %dynm_res_2276
  br label %while_cond_143

while_exit_143:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_ni_2278
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2279 = load i8*, i8** %slice_var_nlist_pc_2085
  %len_res_2280 = call i64 @__omni_slice_len(i8* %col_ptr_2279)
  store i64 %len_res_2280, i64* %var_ncnt_2281
  br label %while_cond_144

while_cond_144:
  %t64_2282 = load i64, i64* %var_ni_2278
  %t64_2283 = load i64, i64* %var_ncnt_2281
  %cond_2284 = icmp slt i64 %t64_2282, %t64_2283
  br i1 %cond_2284, label %while_body_144, label %while_exit_144

while_body_144:
  %slice_load_2285 = load i8*, i8** %slice_var_clist_pc_2081
  %col_ptr_2286 = load i8*, i8** %slice_var_nlist_pc_2085
  %t64_2287 = load i64, i64* %var_ni_2278
  %slice_get_2288 = call i64 @__omni_slice_get(i8* %col_ptr_2286, i64 %t64_2287)
  call void @__omni_slice_append_typed(i8* %slice_load_2285, i64 %slice_get_2288, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_2289 = load i64, i64* %var_ni_2278
  %t_2290 = add i64 %t64_2289, 1
  store i64 %t_2290, i64* %var_ni_2278
  br label %while_cond_144

while_exit_144:
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_ns_i_2291
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2292 = load i8*, i8** %slice_var_nlist_slots_2087
  %len_res_2293 = call i64 @__omni_slice_len(i8* %col_ptr_2292)
  store i64 %len_res_2293, i64* %var_ns_cnt_2294
  br label %while_cond_145

while_cond_145:
  %t64_2295 = load i64, i64* %var_ns_i_2291
  %t64_2296 = load i64, i64* %var_ns_cnt_2294
  %cond_2297 = icmp slt i64 %t64_2295, %t64_2296
  br i1 %cond_2297, label %while_body_145, label %while_exit_145

while_body_145:
  %slice_load_2298 = load i8*, i8** %slice_var_clist_slots_2083
  %col_ptr_2299 = load i8*, i8** %slice_var_nlist_slots_2087
  %t64_2300 = load i64, i64* %var_ns_i_2291
  %slice_get_2301 = call i64 @__omni_slice_get(i8* %col_ptr_2299, i64 %t64_2300)
  call void @__omni_slice_append_typed(i8* %slice_load_2298, i64 %slice_get_2301, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_2302 = load i64, i64* %var_ns_i_2291
  %t_2303 = add i64 %t64_2302, 1
  store i64 %t_2303, i64* %var_ns_i_2291
  br label %while_cond_145

while_exit_145:
  %t64_2304 = load i64, i64* %var_sp_2092
  %t64_2305 = load i64, i64* %var_tlen_2047
  %cond_2306 = icmp eq i64 %t64_2304, %t64_2305
  br i1 %cond_2306, label %if_then_146, label %if_merge_146

if_then_146:
  br label %while_exit_122
if_merge_146:
  call void @__omni_c_return_ptr(i8* null)
  %t64_2307 = load i64, i64* %var_sp_2092
  %t_2308 = add i64 %t64_2307, 1
  store i64 %t_2308, i64* %var_sp_2092
  br label %while_cond_122

while_exit_122:
  %t64_2309 = load i64, i64* %var_has_match_2090
  %cond_2310 = icmp eq i64 %t64_2309, 0
  br i1 %cond_2310, label %if_then_147, label %if_merge_147

if_then_147:
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2311 = load i8*, i8** %slice_var_nlist_slots_2087
  store i8* null, i8** %slice_var_nlist_slots_2087
  call void @__omni_slice_destroy(i8* %clean_slice_2311)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2312 = load i8*, i8** %slice_var_nlist_pc_2085
  store i8* null, i8** %slice_var_nlist_pc_2085
  call void @__omni_slice_destroy(i8* %clean_slice_2312)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2313 = load i8*, i8** %slice_var_clist_slots_2083
  store i8* null, i8** %slice_var_clist_slots_2083
  call void @__omni_slice_destroy(i8* %clean_slice_2313)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2314 = load i8*, i8** %slice_var_clist_pc_2081
  store i8* null, i8** %slice_var_clist_pc_2081
  call void @__omni_slice_destroy(i8* %clean_slice_2314)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2315 = load i8*, i8** %slice_var_best_slots_2072
  store i8* null, i8** %slice_var_best_slots_2072
  call void @__omni_slice_destroy(i8* %clean_slice_2315)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2316 = load i8*, i8** %slice_var_init_slots_2063
  store i8* null, i8** %slice_var_init_slots_2063
  call void @__omni_slice_destroy(i8* %clean_slice_2316)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2317 = load i8*, i8** %slice_var_visited_2054
  store i8* null, i8** %slice_var_visited_2054
  call void @__omni_slice_destroy(i8* %clean_slice_2317)
  ret i64 -581005069656919553
if_merge_147:
  %slice_init_2319 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_2319, i8** %slice_var_m_out_2318
  %slice_load_2320 = load i8*, i8** %slice_var_m_out_2318
  %ptr_ld_2321 = load i8*, i8** %param_text_2021
  %p2i64_2322 = ptrtoint i8* %ptr_ld_2321 to i64
  call void @__omni_slice_append_typed(i8* %slice_load_2320, i64 %p2i64_2322, i64 1)
  %slice_load_2323 = load i8*, i8** %slice_var_m_out_2318
  %t64_2324 = load i64, i64* %var_ngroups_2031
  call void @__omni_slice_append_typed(i8* %slice_load_2323, i64 %t64_2324, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_mi_2325
  br label %while_cond_148

while_cond_148:
  %t64_2326 = load i64, i64* %var_mi_2325
  %t64_2327 = load i64, i64* %var_nslots_2044
  %cond_2328 = icmp slt i64 %t64_2326, %t64_2327
  br i1 %cond_2328, label %while_body_148, label %while_exit_148

while_body_148:
  %slice_load_2329 = load i8*, i8** %slice_var_m_out_2318
  %col_ptr_2330 = load i8*, i8** %slice_var_best_slots_2072
  %t64_2331 = load i64, i64* %var_mi_2325
  %slice_get_2332 = call i64 @__omni_slice_get(i8* %col_ptr_2330, i64 %t64_2331)
  call void @__omni_slice_append_typed(i8* %slice_load_2329, i64 %slice_get_2332, i64 0)
  call void @__omni_c_return_ptr(i8* null)
  %t64_2333 = load i64, i64* %var_mi_2325
  %t_2334 = add i64 %t64_2333, 1
  store i64 %t_2334, i64* %var_mi_2325
  br label %while_cond_148

while_exit_148:
  %ret_ptr_ld_2335 = load i8*, i8** %slice_var_m_out_2318
  call void @__omni_c_return_ptr(i8* %ret_ptr_ld_2335)
  %ret_ptr_i64_2336 = ptrtoint i8* %ret_ptr_ld_2335 to i64
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2337 = load i8*, i8** %slice_var_nlist_slots_2087
  store i8* null, i8** %slice_var_nlist_slots_2087
  call void @__omni_slice_destroy(i8* %clean_slice_2337)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2338 = load i8*, i8** %slice_var_nlist_pc_2085
  store i8* null, i8** %slice_var_nlist_pc_2085
  call void @__omni_slice_destroy(i8* %clean_slice_2338)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2339 = load i8*, i8** %slice_var_clist_slots_2083
  store i8* null, i8** %slice_var_clist_slots_2083
  call void @__omni_slice_destroy(i8* %clean_slice_2339)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2340 = load i8*, i8** %slice_var_clist_pc_2081
  store i8* null, i8** %slice_var_clist_pc_2081
  call void @__omni_slice_destroy(i8* %clean_slice_2340)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2341 = load i8*, i8** %slice_var_best_slots_2072
  store i8* null, i8** %slice_var_best_slots_2072
  call void @__omni_slice_destroy(i8* %clean_slice_2341)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2342 = load i8*, i8** %slice_var_init_slots_2063
  store i8* null, i8** %slice_var_init_slots_2063
  call void @__omni_slice_destroy(i8* %clean_slice_2342)
  ; [RAII Slice Cleanup at Return]
  %clean_slice_2343 = load i8*, i8** %slice_var_visited_2054
  store i8* null, i8** %slice_var_visited_2054
  call void @__omni_slice_destroy(i8* %clean_slice_2343)
  ret i64 %ret_ptr_i64_2336
}

define i64 @__omni_re_impl___omni_regex_search(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_re_obj_2346 = alloca i8*
  %param_text_2349 = alloca i8*
  store i8* null, i8** %param_re_obj_2346
  store i8* null, i8** %param_text_2349
  %param_unset_re_obj_2344 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_re_obj_2344 = select i1 %param_unset_re_obj_2344, i64 0, i64 %arg0
  %ptr_cast_re_obj_2345 = inttoptr i64 %param_dsel_re_obj_2344 to i8*
  store i8* %ptr_cast_re_obj_2345, i8** %param_re_obj_2346
  %param_unset_text_2347 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_text_2347 = select i1 %param_unset_text_2347, i64 0, i64 %arg1
  %param_strp_text_2348 = inttoptr i64 %param_dsel_text_2347 to i8*
  store i8* %param_strp_text_2348, i8** %param_text_2349
  %slice_ptr_2350 = load i8*, i8** %param_re_obj_2346
  %p2i64_2351 = ptrtoint i8* %slice_ptr_2350 to i64
  %ptr_ld_2352 = load i8*, i8** %param_text_2349
  %p2i64_2353 = ptrtoint i8* %ptr_ld_2352 to i64
  %fn_ret_2354 = call i64 @__omni_re_impl_re_exec(i64 %p2i64_2351, i64 %p2i64_2353, i64 0, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 %fn_ret_2354
}

define i64 @__omni_re_impl___omni_regex_match(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_re_obj_2357 = alloca i8*
  %param_text_2360 = alloca i8*
  store i8* null, i8** %param_re_obj_2357
  store i8* null, i8** %param_text_2360
  %param_unset_re_obj_2355 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_re_obj_2355 = select i1 %param_unset_re_obj_2355, i64 0, i64 %arg0
  %ptr_cast_re_obj_2356 = inttoptr i64 %param_dsel_re_obj_2355 to i8*
  store i8* %ptr_cast_re_obj_2356, i8** %param_re_obj_2357
  %param_unset_text_2358 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_text_2358 = select i1 %param_unset_text_2358, i64 0, i64 %arg1
  %param_strp_text_2359 = inttoptr i64 %param_dsel_text_2358 to i8*
  store i8* %param_strp_text_2359, i8** %param_text_2360
  %slice_ptr_2361 = load i8*, i8** %param_re_obj_2357
  %p2i64_2362 = ptrtoint i8* %slice_ptr_2361 to i64
  %ptr_ld_2363 = load i8*, i8** %param_text_2360
  %p2i64_2364 = ptrtoint i8* %ptr_ld_2363 to i64
  %fn_ret_2365 = call i64 @__omni_re_impl_re_exec(i64 %p2i64_2362, i64 %p2i64_2364, i64 1, i64 0, i64 -581005069656919554, i64 -581005069656919554)
  ret i64 %fn_ret_2365
}

define i64 @__omni_re_impl___omni_regex_group(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_m_2368 = alloca i8*
  %param_idx_2370 = alloca i64
  %var_text_2380 = alloca i64
  %var_ngroups_2383 = alloca i64
  %var_s_2396 = alloca i64
  %var_e_2403 = alloca i64
  %str_var_s_txt_2415 = alloca i8*
  store i8* null, i8** %param_m_2368
  store i8* null, i8** %str_var_s_txt_2415
  %param_unset_m_2366 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_m_2366 = select i1 %param_unset_m_2366, i64 0, i64 %arg0
  %ptr_cast_m_2367 = inttoptr i64 %param_dsel_m_2366 to i8*
  store i8* %ptr_cast_m_2367, i8** %param_m_2368
  %param_unset_idx_2369 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_idx_2369 = select i1 %param_unset_idx_2369, i64 0, i64 %arg1
  store i64 %param_dsel_idx_2369, i64* %param_idx_2370
  %slice_ptr_2372 = load i8*, i8** %param_m_2368
  %p2i64_2374 = ptrtoint i8* %slice_ptr_2372 to i64
  %cond_2373 = icmp eq i64 %p2i64_2374, 0
  br i1 %cond_2373, label %sc_or_short_2371, label %sc_or_rhs_2371

sc_or_short_2371:
  br label %sc_or_merge_2371

sc_or_rhs_2371:
  %slice_ptr_2375 = load i8*, i8** %param_m_2368
  %null_cmp_2376 = icmp eq i8* %slice_ptr_2375, null
  br label %sc_or_done_2371

sc_or_done_2371:
  br label %sc_or_merge_2371

sc_or_merge_2371:
  %or_cond_2377 = phi i1 [ true, %sc_or_short_2371 ], [ %null_cmp_2376, %sc_or_done_2371 ]
  br i1 %or_cond_2377, label %if_then_149, label %if_merge_149

if_then_149:
  ret i64 -581005069656919553
if_merge_149:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2378 = load i8*, i8** %param_m_2368
  %slice_get_2379 = call i64 @__omni_slice_get(i8* %col_ptr_2378, i64 0)
  store i64 %slice_get_2379, i64* %var_text_2380
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2381 = load i8*, i8** %param_m_2368
  %slice_get_2382 = call i64 @__omni_slice_get(i8* %col_ptr_2381, i64 1)
  store i64 %slice_get_2382, i64* %var_ngroups_2383
  %t64_2385 = load i64, i64* %param_idx_2370
  %cond_2386 = icmp slt i64 %t64_2385, 0
  br i1 %cond_2386, label %sc_or_short_2384, label %sc_or_rhs_2384

sc_or_short_2384:
  br label %sc_or_merge_2384

sc_or_rhs_2384:
  %t64_2387 = load i64, i64* %param_idx_2370
  %t64_2388 = load i64, i64* %var_ngroups_2383
  %cond_2389 = icmp sge i64 %t64_2387, %t64_2388
  br label %sc_or_done_2384

sc_or_done_2384:
  br label %sc_or_merge_2384

sc_or_merge_2384:
  %or_cond_2390 = phi i1 [ true, %sc_or_short_2384 ], [ %cond_2389, %sc_or_done_2384 ]
  br i1 %or_cond_2390, label %if_then_150, label %if_merge_150

if_then_150:
  ret i64 -581005069656919553
if_merge_150:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2391 = load i8*, i8** %param_m_2368
  %t64_2392 = load i64, i64* %param_idx_2370
  %t_2393 = mul i64 %t64_2392, 2
  %t_2394 = add i64 2, %t_2393
  %slice_get_2395 = call i64 @__omni_slice_get(i8* %col_ptr_2391, i64 %t_2394)
  store i64 %slice_get_2395, i64* %var_s_2396
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2397 = load i8*, i8** %param_m_2368
  %t64_2398 = load i64, i64* %param_idx_2370
  %t_2399 = mul i64 %t64_2398, 2
  %t_2400 = add i64 2, %t_2399
  %t_2401 = add i64 %t_2400, 1
  %slice_get_2402 = call i64 @__omni_slice_get(i8* %col_ptr_2397, i64 %t_2401)
  store i64 %slice_get_2402, i64* %var_e_2403
  %t64_2405 = load i64, i64* %var_s_2396
  %cond_2406 = icmp slt i64 %t64_2405, 0
  br i1 %cond_2406, label %sc_or_short_2404, label %sc_or_rhs_2404

sc_or_short_2404:
  br label %sc_or_merge_2404

sc_or_rhs_2404:
  %t64_2407 = load i64, i64* %var_e_2403
  %t64_2408 = load i64, i64* %var_s_2396
  %cond_2409 = icmp slt i64 %t64_2407, %t64_2408
  br label %sc_or_done_2404

sc_or_done_2404:
  br label %sc_or_merge_2404

sc_or_merge_2404:
  %or_cond_2410 = phi i1 [ true, %sc_or_short_2404 ], [ %cond_2409, %sc_or_done_2404 ]
  br i1 %or_cond_2410, label %if_then_151, label %if_merge_151

if_then_151:
  ret i64 -581005069656919553
if_merge_151:
  %str_lit_eval_2411 = getelementptr inbounds [1 x i8], [1 x i8]* @.str.re_0, i64 0, i64 0
  call void @__omni_c_return_ptr(i8* null)
  %t64_2412 = load i64, i64* %var_text_2380
  %int_str_2413 = call i8* @__omni_int_to_str(i64 %t64_2412)
  %concat_2414 = call i8* @__omni_str_concat(i8* %str_lit_eval_2411, i8* %int_str_2413)
  store i8* %concat_2414, i8** %str_var_s_txt_2415
  %t64_2416 = load i64, i64* %var_s_2396
  %t64_2417 = load i64, i64* %var_e_2403
  %var_str_ptr_2418 = load i8*, i8** %str_var_s_txt_2415
  %str_slice_2419 = call i8* @__omni_str_slice_step(i8* %var_str_ptr_2418, i64 %t64_2416, i64 %t64_2417, i64 1, i64 1, i64 1)
  call void @__omni_c_return_ptr(i8* %str_slice_2419)
  call void @__omni_c_return_ptr(i8* %str_slice_2419)
  %p2i64_2420 = ptrtoint i8* %str_slice_2419 to i64
  ; [Perceus RC Release at Return]
  %clean_rc_2421 = load i8*, i8** %str_var_s_txt_2415
  store i8* null, i8** %str_var_s_txt_2415
  call void @__omni_rc_release(i8* %clean_rc_2421)
  ret i64 %p2i64_2420
}

define i64 @__omni_re_impl___omni_regex_groups(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_m_2424 = alloca i8*
  %slice_var_out_2425 = alloca i8*
  %var_ngroups_2438 = alloca i64
  %var_i_2439 = alloca i64
  store i8* null, i8** %param_m_2424
  store i8* null, i8** %slice_var_out_2425
  %param_unset_m_2422 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_m_2422 = select i1 %param_unset_m_2422, i64 0, i64 %arg0
  %ptr_cast_m_2423 = inttoptr i64 %param_dsel_m_2422 to i8*
  store i8* %ptr_cast_m_2423, i8** %param_m_2424
  %slice_init_2426 = call i8* @__omni_slice_create(i64 4)
  store i8* %slice_init_2426, i8** %slice_var_out_2425
  %slice_ptr_2428 = load i8*, i8** %param_m_2424
  %p2i64_2430 = ptrtoint i8* %slice_ptr_2428 to i64
  %cond_2429 = icmp eq i64 %p2i64_2430, 0
  br i1 %cond_2429, label %sc_or_short_2427, label %sc_or_rhs_2427

sc_or_short_2427:
  br label %sc_or_merge_2427

sc_or_rhs_2427:
  %slice_ptr_2431 = load i8*, i8** %param_m_2424
  %null_cmp_2432 = icmp eq i8* %slice_ptr_2431, null
  br label %sc_or_done_2427

sc_or_done_2427:
  br label %sc_or_merge_2427

sc_or_merge_2427:
  %or_cond_2433 = phi i1 [ true, %sc_or_short_2427 ], [ %null_cmp_2432, %sc_or_done_2427 ]
  br i1 %or_cond_2433, label %if_then_152, label %if_merge_152

if_then_152:
  %ret_ptr_ld_2434 = load i8*, i8** %slice_var_out_2425
  call void @__omni_c_return_ptr(i8* %ret_ptr_ld_2434)
  %ret_ptr_i64_2435 = ptrtoint i8* %ret_ptr_ld_2434 to i64
  ret i64 %ret_ptr_i64_2435
if_merge_152:
  call void @__omni_c_return_ptr(i8* null)
  %col_ptr_2436 = load i8*, i8** %param_m_2424
  %slice_get_2437 = call i64 @__omni_slice_get(i8* %col_ptr_2436, i64 1)
  store i64 %slice_get_2437, i64* %var_ngroups_2438
  call void @__omni_c_return_ptr(i8* null)
  store i64 1, i64* %var_i_2439
  br label %while_cond_153

while_cond_153:
  %t64_2440 = load i64, i64* %var_i_2439
  %t64_2441 = load i64, i64* %var_ngroups_2438
  %cond_2442 = icmp slt i64 %t64_2440, %t64_2441
  br i1 %cond_2442, label %while_body_153, label %while_exit_153

while_body_153:
  %slice_load_2443 = load i8*, i8** %slice_var_out_2425
  %slice_ptr_2444 = load i8*, i8** %param_m_2424
  %p2i64_2445 = ptrtoint i8* %slice_ptr_2444 to i64
  %t64_2446 = load i64, i64* %var_i_2439
  %fn_ret_2447 = call i64 @__omni_re_impl___omni_regex_group(i64 %p2i64_2445, i64 %t64_2446, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %ret_ptr_2448 = inttoptr i64 %fn_ret_2447 to i8*
  call void @__omni_c_return_ptr(i8* %ret_ptr_2448)
  %p2i64_2449 = ptrtoint i8* %ret_ptr_2448 to i64
  call void @__omni_slice_append_typed(i8* %slice_load_2443, i64 %p2i64_2449, i64 1)
  call void @__omni_c_return_ptr(i8* null)
  %t64_2450 = load i64, i64* %var_i_2439
  %t_2451 = add i64 %t64_2450, 1
  store i64 %t_2451, i64* %var_i_2439
  br label %while_cond_153

while_exit_153:
  %ret_ptr_ld_2452 = load i8*, i8** %slice_var_out_2425
  call void @__omni_c_return_ptr(i8* %ret_ptr_ld_2452)
  %ret_ptr_i64_2453 = ptrtoint i8* %ret_ptr_ld_2452 to i64
  ret i64 %ret_ptr_i64_2453
}

define i64 @__omni_re_impl___omni_regex_sub(i64 %arg0, i64 %arg1, i64 %arg2, i64 %arg3, i64 %arg4, i64 %arg5) {
entry:
  %param_re_obj_2456 = alloca i8*
  %param_repl_2459 = alloca i8*
  %param_text_2462 = alloca i8*
  %str_var_out_2464 = alloca i8*
  %var_tlen_2467 = alloca i64
  %var_pos_2468 = alloca i64
  %var_m_2478 = alloca i64
  %var_ms_2499 = alloca i64
  %var_me_2503 = alloca i64
  store i8* null, i8** %param_re_obj_2456
  store i8* null, i8** %param_repl_2459
  store i8* null, i8** %param_text_2462
  store i8* null, i8** %str_var_out_2464
  %param_unset_re_obj_2454 = icmp eq i64 %arg0, -581005069656919554
  %param_dsel_re_obj_2454 = select i1 %param_unset_re_obj_2454, i64 0, i64 %arg0
  %ptr_cast_re_obj_2455 = inttoptr i64 %param_dsel_re_obj_2454 to i8*
  store i8* %ptr_cast_re_obj_2455, i8** %param_re_obj_2456
  %param_unset_repl_2457 = icmp eq i64 %arg1, -581005069656919554
  %param_dsel_repl_2457 = select i1 %param_unset_repl_2457, i64 0, i64 %arg1
  %param_strp_repl_2458 = inttoptr i64 %param_dsel_repl_2457 to i8*
  store i8* %param_strp_repl_2458, i8** %param_repl_2459
  %param_unset_text_2460 = icmp eq i64 %arg2, -581005069656919554
  %param_dsel_text_2460 = select i1 %param_unset_text_2460, i64 0, i64 %arg2
  %param_strp_text_2461 = inttoptr i64 %param_dsel_text_2460 to i8*
  store i8* %param_strp_text_2461, i8** %param_text_2462
  %str_lit_eval_2463 = getelementptr inbounds [1 x i8], [1 x i8]* @.str.re_0, i64 0, i64 0
  store i8* %str_lit_eval_2463, i8** %str_var_out_2464
  call void @__omni_c_return_ptr(i8* null)
  %var_str_ptr_2465 = load i8*, i8** %param_text_2462
  %str_len_2466 = call i64 @__omni_str_len(i8* %var_str_ptr_2465)
  store i64 %str_len_2466, i64* %var_tlen_2467
  call void @__omni_c_return_ptr(i8* null)
  store i64 0, i64* %var_pos_2468
  br label %while_cond_154

while_cond_154:
  %t64_2469 = load i64, i64* %var_pos_2468
  %t64_2470 = load i64, i64* %var_tlen_2467
  %cond_2471 = icmp sle i64 %t64_2469, %t64_2470
  br i1 %cond_2471, label %while_body_154, label %while_exit_154

while_body_154:
  call void @__omni_c_return_ptr(i8* null)
  %slice_ptr_2472 = load i8*, i8** %param_re_obj_2456
  %p2i64_2473 = ptrtoint i8* %slice_ptr_2472 to i64
  %ptr_ld_2474 = load i8*, i8** %param_text_2462
  %p2i64_2475 = ptrtoint i8* %ptr_ld_2474 to i64
  %t64_2476 = load i64, i64* %var_pos_2468
  %fn_ret_2477 = call i64 @__omni_re_impl_re_exec(i64 %p2i64_2473, i64 %p2i64_2475, i64 0, i64 %t64_2476, i64 -581005069656919554, i64 -581005069656919554)
  store i64 %fn_ret_2477, i64* %var_m_2478
  %t64_2480 = load i64, i64* %var_m_2478
  %cond_2481 = icmp eq i64 %t64_2480, 0
  br i1 %cond_2481, label %sc_or_short_2479, label %sc_or_rhs_2479

sc_or_short_2479:
  br label %sc_or_merge_2479

sc_or_rhs_2479:
  %t64_2482 = load i64, i64* %var_m_2478
  %null_s1_2484 = icmp eq i64 %t64_2482, -581005069656919553
  %null_s2_2484 = icmp eq i64 %t64_2482, -581005069656919554
  %null_cmp_2483 = or i1 %null_s1_2484, %null_s2_2484
  br label %sc_or_done_2479

sc_or_done_2479:
  br label %sc_or_merge_2479

sc_or_merge_2479:
  %or_cond_2486 = phi i1 [ true, %sc_or_short_2479 ], [ %null_cmp_2483, %sc_or_done_2479 ]
  br i1 %or_cond_2486, label %if_then_155, label %if_merge_155

if_then_155:
  %t64_2487 = load i64, i64* %var_pos_2468
  %t64_2488 = load i64, i64* %var_tlen_2467
  %cond_2489 = icmp slt i64 %t64_2487, %t64_2488
  br i1 %cond_2489, label %if_then_156, label %if_merge_156

if_then_156:
  %var_str_ptr_2490 = load i8*, i8** %str_var_out_2464
  call void @__omni_c_return_ptr(i8* null)
  %t64_2491 = load i64, i64* %var_pos_2468
  %t64_2492 = load i64, i64* %var_tlen_2467
  %var_str_ptr_2493 = load i8*, i8** %param_text_2462
  %str_slice_2494 = call i8* @__omni_str_slice_step(i8* %var_str_ptr_2493, i64 %t64_2491, i64 %t64_2492, i64 1, i64 1, i64 1)
  call void @__omni_c_return_ptr(i8* %str_slice_2494)
  call void @__omni_c_return_ptr(i8* null)
  %concat_2495 = call i8* @__omni_str_concat(i8* %var_str_ptr_2490, i8* %str_slice_2494)
  store i8* %concat_2495, i8** %str_var_out_2464
  br label %if_merge_156

if_merge_156:
  br label %while_exit_154
if_merge_155:
  call void @__omni_c_return_ptr(i8* null)
  %t64_2496 = load i64, i64* %var_m_2478
  %i64_to_p_2497 = inttoptr i64 %t64_2496 to i8*
  %slice_get_2498 = call i64 @__omni_slice_get(i8* %i64_to_p_2497, i64 2)
  store i64 %slice_get_2498, i64* %var_ms_2499
  call void @__omni_c_return_ptr(i8* null)
  %t64_2500 = load i64, i64* %var_m_2478
  %i64_to_p_2501 = inttoptr i64 %t64_2500 to i8*
  %slice_get_2502 = call i64 @__omni_slice_get(i8* %i64_to_p_2501, i64 3)
  store i64 %slice_get_2502, i64* %var_me_2503
  %t64_2504 = load i64, i64* %var_ms_2499
  %t64_2505 = load i64, i64* %var_pos_2468
  %cond_2506 = icmp sgt i64 %t64_2504, %t64_2505
  br i1 %cond_2506, label %if_then_157, label %if_merge_157

if_then_157:
  %var_str_ptr_2507 = load i8*, i8** %str_var_out_2464
  call void @__omni_c_return_ptr(i8* null)
  %t64_2508 = load i64, i64* %var_pos_2468
  %t64_2509 = load i64, i64* %var_ms_2499
  %var_str_ptr_2510 = load i8*, i8** %param_text_2462
  %str_slice_2511 = call i8* @__omni_str_slice_step(i8* %var_str_ptr_2510, i64 %t64_2508, i64 %t64_2509, i64 1, i64 1, i64 1)
  call void @__omni_c_return_ptr(i8* %str_slice_2511)
  call void @__omni_c_return_ptr(i8* null)
  %concat_2512 = call i8* @__omni_str_concat(i8* %var_str_ptr_2507, i8* %str_slice_2511)
  store i8* %concat_2512, i8** %str_var_out_2464
  br label %if_merge_157

if_merge_157:
  %var_str_ptr_2513 = load i8*, i8** %str_var_out_2464
  %var_str_ptr_2514 = load i8*, i8** %param_repl_2459
  %concat_2515 = call i8* @__omni_str_concat(i8* %var_str_ptr_2513, i8* %var_str_ptr_2514)
  store i8* %concat_2515, i8** %str_var_out_2464
  %t64_2516 = load i64, i64* %var_me_2503
  %t64_2517 = load i64, i64* %var_ms_2499
  %cond_2518 = icmp eq i64 %t64_2516, %t64_2517
  br i1 %cond_2518, label %if_then_158, label %if_else_158

if_then_158:
  %t64_2519 = load i64, i64* %var_ms_2499
  %t64_2520 = load i64, i64* %var_tlen_2467
  %cond_2521 = icmp slt i64 %t64_2519, %t64_2520
  br i1 %cond_2521, label %if_then_159, label %if_merge_159

if_then_159:
  %var_str_ptr_2522 = load i8*, i8** %str_var_out_2464
  call void @__omni_c_return_ptr(i8* null)
  %t64_2523 = load i64, i64* %var_ms_2499
  %t64_2524 = load i64, i64* %var_ms_2499
  %t_2525 = add i64 %t64_2524, 1
  %var_str_ptr_2526 = load i8*, i8** %param_text_2462
  %str_slice_2527 = call i8* @__omni_str_slice_step(i8* %var_str_ptr_2526, i64 %t64_2523, i64 %t_2525, i64 1, i64 1, i64 1)
  call void @__omni_c_return_ptr(i8* %str_slice_2527)
  call void @__omni_c_return_ptr(i8* null)
  %concat_2528 = call i8* @__omni_str_concat(i8* %var_str_ptr_2522, i8* %str_slice_2527)
  store i8* %concat_2528, i8** %str_var_out_2464
  br label %if_merge_159

if_merge_159:
  call void @__omni_c_return_ptr(i8* null)
  %t64_2529 = load i64, i64* %var_ms_2499
  %t_2530 = add i64 %t64_2529, 1
  store i64 %t_2530, i64* %var_pos_2468
  br label %if_merge_158

if_else_158:
  call void @__omni_c_return_ptr(i8* null)
  %t64_2531 = load i64, i64* %var_me_2503
  store i64 %t64_2531, i64* %var_pos_2468
  br label %if_merge_158

if_merge_158:
  br label %while_cond_154

while_exit_154:
  %ret_ptr_ld_2532 = load i8*, i8** %str_var_out_2464
  call void @__omni_c_return_ptr(i8* %ret_ptr_ld_2532)
  %ret_ptr_i64_2533 = ptrtoint i8* %ret_ptr_ld_2532 to i64
  ret i64 %ret_ptr_i64_2533
}

; === Universal Bare-Metal Regex Runtime ABI Wrappers ===

define i8* @__omni_regex_compile(i64 %p64, i64 %flags) {
entry:
  %r = call i64 @__omni_re_impl___omni_regex_compile(i64 %p64, i64 %flags, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %rp = inttoptr i64 %r to i8*
  ret i8* %rp
}

define i8* @__omni_regex_search(i64 %r64, i64 %t64) {
entry:
  %m = call i64 @__omni_re_impl___omni_regex_search(i64 %r64, i64 %t64, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %mp = inttoptr i64 %m to i8*
  ret i8* %mp
}

define i8* @__omni_regex_match(i64 %r64, i64 %t64) {
entry:
  %m = call i64 @__omni_re_impl___omni_regex_match(i64 %r64, i64 %t64, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %mp = inttoptr i64 %m to i8*
  ret i8* %mp
}

define i8* @__omni_regex_group(i64 %m64, i64 %idx) {
entry:
  %g = call i64 @__omni_re_impl___omni_regex_group(i64 %m64, i64 %idx, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %gp = inttoptr i64 %g to i8*
  ret i8* %gp
}

define i8* @__omni_regex_groups(i64 %m64) {
entry:
  %gs = call i64 @__omni_re_impl___omni_regex_groups(i64 %m64, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %gsp = inttoptr i64 %gs to i8*
  ret i8* %gsp
}

define i8* @__omni_regex_sub(i64 %r64, i64 %p64, i64 %t64) {
entry:
  %s = call i64 @__omni_re_impl___omni_regex_sub(i64 %r64, i64 %p64, i64 %t64, i64 -581005069656919554, i64 -581005069656919554, i64 -581005069656919554)
  %sp = inttoptr i64 %s to i8*
  ret i8* %sp
}
