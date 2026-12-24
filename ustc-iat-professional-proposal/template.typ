#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let safe(k)=if blind{""}else{g(k)}
  let cn=(..latin-serif,..zh-serif)
  let base=(width:522pt,height:260mm,margin:(left:24mm,right:22mm,top:20mm,bottom:20mm))
  let txt(c)=block(width:100%,{set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false);c})
  let ctr(c,n:16pt,w:"bold")=align(center,text(c,font:cn,size:n,weight:w))
  let cell(v)=block(width:100%,stroke:(bottom:.55pt),inset:(bottom:3pt),txt(v))
  let leaf(c)=page(..base,header:none,footer:none,numbering:none,c)
  let mark(a)=if a{[☑]}else{[□]}
  let title(c)=block(width:100%,sticky:true,above:8pt,below:5pt,txt(text(c,size:14pt,weight:"bold")))
  let boxtext(c)=block(width:100%,inset:6pt,stroke:.55pt,c)
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  if not blind{
    leaf({
      set par(first-line-indent:0pt,justify:false)
      ctr([中国科学技术大学],n:26pt);v(8mm)
      ctr([专业学位研究生学位申请成果开题报告],n:22pt);v(12mm)
      set text(size:16pt)
      grid(columns:(53mm,1fr),row-gutter:9pt,align:left+horizon,
        txt([学位申请成果题目：]),cell(meta.title),txt([学生姓名：]),cell(names.join("、")),
        txt([学生学号：]),cell(g("student_id")),txt([校内导师：]),cell(g("advisor")),
        txt([第二导师：]),cell(g("second_advisor")),txt([实践导师：]),cell(g("practice_advisor")),
        txt([所在院系：]),cell(g("school")),txt([专业类别：]),cell(g("category")),
        txt([专业领域：]),cell(g("field")),txt([填表日期：]),cell(g("form_date")))
      v(1fr);ctr([中国科学技术大学研究生院培养处],n:14pt)
      v(5pt);ctr([二零二五年三月　制表],n:12pt,w:"regular")
    })
    leaf({
      ctr([说　明],n:22pt);v(12mm)
      set text(size:16pt);set par(leading:8pt,spacing:8pt)
      enum(
        [学位申请成果开题报告是研究生培养过程管理的一环，按本表填写。],
        [在学位授予点或培养单位组织的学术报告会上报告，听取意见、论证后填写。],
        [由导师签署后交培养单位研究生教学管理办公室存档。],
        [研究生在提交学位申请时，须提交学位申请成果开题报告。],
      )
    })
  }
  set page(..base,header:none,footer:none,numbering:none)
  title([一、简况])
  let options=("专题研究类论文","调研报告","案例分析报告","产品设计（作品创作）","方案设计","其他")
  set table(stroke:.55pt)
  table(columns:(25mm,1fr),align:left+top,inset:5pt,
    ..if not blind{
     (txt([研究生简况]),txt(grid(columns:(1.25fr,1fr,.65fr),column-gutter:5pt,
       [姓名：#names.join("、")],[学号：#safe("student_id")],[性别：#safe("gender")])))
    }else{()},
    txt([培养方式]),txt([#mark(g("study_mode")=="全日制") 全日制　#mark(g("study_mode")=="非全日制") 非全日制]),
    txt([专业学位硕士]),txt(options.map(x=>[#mark(g("output_kind")==x) #x]).join(h(5pt))),
    txt([学位申请成果题目]),txt([中文：#meta.title#parbreak()英文：#g("title_en")]),
    txt([摘　要]),{
      if "abstract" in slots{slots.abstract}
      if "abstract-en" in slots{slots.at("abstract-en")}
    },
    txt([关键词]),txt([中文：#meta.keywords_list.join(" ")#parbreak()英文：#meta.keywords_en_list.join(" / ")]),
    txt([选题来源]),txt(g("origin")),
  )
  title([二、选题依据])
  boxtext({
    slots.body
    if slots.bibliography not in (none,[]){
      title([主要参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
    }
  })
  let part(k,t,sticky:false)=if k in slots or not blind{
    title(t)
    block(sticky:sticky,above:0pt,below:0pt,boxtext(if k in slots{slots.at(k)}else{v(5mm)}))
  }
  if "novelty" in slots{part("novelty",[三、研究的创新之处])}
  part("research-methods",[四、研究方法与技术路线])
  part("expected-results",[五、预期成果])
  part(if blind{"publications-blind"}else{"publications"},[六、已取得的与学位申请成果研究内容相关的成果])
  part("research-schedule",[七、研究计划与进度安排],sticky:not blind and "appendix" not in slots and "acknowledgements" not in slots)
  if "appendix" in slots{part("appendix",[附录],sticky:not blind and "acknowledgements" not in slots)}
  if not blind{
    let sign=block(breakable:false,above:9mm,align(right,block(width:76mm,txt({
      [研究生本人签名：];parbreak();[校内导师（主导师）签名：];parbreak();[实践导师签名：]
      v(6pt);if g("sign_date")==""{[年　月　日]}else{g("sign_date")}
    }))))
    if "acknowledgements" in slots{
      let tail={slots.acknowledgements;sign}
      context if measure(tail,width:522pt - 46mm).height < 140mm{block(breakable:false,tail)}else{tail}
    }else{sign}
  }
}
