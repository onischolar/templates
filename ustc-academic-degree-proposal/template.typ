#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let safe(k)=if blind{""}else{g(k)}
  let cn=(..latin-serif,..zh-serif)
  let cover=(paper:"a4",margin:(x:19.05mm,y:25.4mm),header:none,footer:none,numbering:none)
  let frame=(paper:"a4",margin:(left:30mm,right:20mm,top:25.01mm,bottom:23mm),header:none)
  set document(title:meta.title,author:names)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:3.6pt,spacing:3.6pt,first-line-indent:(amount:2em,all:true),justify:true)
  let flat(c)=block(width:100%,{set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false);c})
  let ctr(c,n:16pt,w:"bold")=align(center,text(c,size:n,weight:w))
  let title(c,n:15pt)=block(width:100%,sticky:true,above:10pt,below:5pt,flat(text(c,size:n,weight:"bold")))
  let field(c)=block(width:100%,stroke:(bottom:.6pt),inset:(bottom:2pt),flat(c))
  let mark(k,x)=if g(k)==x{[☑ #x]}else{[□ #x]}
  let degree=[#mark("degree_type","学术学位硕士")　#mark("degree_type","学术学位博士")]
  let mode=[#mark("study_mode","全日制")　#mark("study_mode","非全日制")]
  let full=slots.keys().any(k=>k in ("abstract","abstract-en","appendix"))
  if not blind and (full or names.len()>0){
    page(..cover,{
      ctr([中国科学技术大学],n:26pt);v(8mm)
      ctr([学术学位研究生学位论文开题报告],n:26pt);v(20mm)
      set text(size:20pt)
      grid(columns:(45mm,1fr),row-gutter:10pt,align:left+horizon,
        ..(([论文题目：],meta.title),([学生姓名：],names.join("、")),([学生学号：],g("student_id")),
        ([指导教师：],g("advisor")),([第二导师：],g("second_advisor")),([所在院系：],g("school")),
        ([学科专业：],g("major")),([研究方向：],g("direction")),([填表日期：],g("form_date"))).map(((k,val))=>(k,field(val))).flatten())
      v(1fr);ctr([中国科学技术大学研究生院培养处],n:15pt)
      v(5pt);ctr([二零二五年三月　制表],n:15pt,w:"regular")
    })
    page(..cover,{
      ctr([说　明],n:22pt);v(12mm)
      set text(size:18pt)
      set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
      enum(
        [学位论文的开题报告是保证论文质量的一个重要环节。为加强研究生培养过程管理、规范开题报告，填写此表。],
        [在学位授予点或培养单位组织的学术报告会上报告；听取意见、论证后再填写。],
        [导师签字后，交培养单位研究生教学管理办公室存档。],
        [研究生提交学位申请时，须提交学位论文开题报告。],
      )
    })
  }
  set page(..frame,footer-descent:36%,numbering:"1")
  counter(page).update(1)
  set table(stroke:.55pt,inset:5pt,align:left+top)
  if full{
    title([一、简况],n:16pt)
    table(columns:(20mm,18mm,1fr),
      ..if not blind{(
        table.cell(rowspan:3)[研究生简况],
        table.cell(colspan:2,flat([姓名：#names.join("、")　学号：#safe("student_id")　性别：#safe("gender")])),
        [学生类别],degree,[培养方式],mode,
      )}else{(table.cell(rowspan:2)[研究生简况],[学生类别],degree,[培养方式],mode)},
      table.cell(rowspan:2)[论文题目],[中文],flat(meta.title),[英文],flat(g("title_en")),
      table.cell(rowspan:3)[论文摘要和关键词],
      [摘要],{
        if "abstract" in slots{slots.abstract}
        if "abstract-en" in slots{slots.at("abstract-en")}
      },
      [中文词],flat(meta.keywords_list.join(" ")),
      [英文词],flat(meta.keywords_en_list.join(" / ")),
    )
    pagebreak(weak:true)
  }
  title([二、选题依据])
  block(width:100%,stroke:.55pt,inset:6pt,{
    slots.body
    if slots.bibliography not in (none,[]){
      title([主要参考文献],n:12pt)
      render-bib(slots.bibliography,size:12pt,leading:3.6pt,entry-spacing:3.6pt)
    }
  })
  let part(k,t,required:true)=if k in slots or (required and full){
    title(t)
    block(width:100%,inset:6pt,stroke:.55pt,if k in slots{slots.at(k)}else{v(10mm)})
  }
  part("novelty",[三、研究的创新之处],required:g("degree_type")=="学术学位博士")
  part("research-methods",[四、研究方法与技术路线])
  part("expected-results",[五、预期成果])
  part(if blind{"publications-blind"}else{"publications"},[六、已取得的与论文研究内容相关的成果])
  part("research-schedule",[七、研究计划与进度安排])
  if "appendix" in slots{part("appendix",[附录])}
  if not blind{
    if "acknowledgements" in slots{slots.acknowledgements}
    if full or names.len()>0{
      v(9mm)
      block(breakable:false,align(right,block(width:77mm,flat({
        [研究生本人签名：];parbreak();[指导教师（主导师）签名：]
        v(6pt);if g("sign_date")==""{[年　月　日]}else{g("sign_date")}
      }))))
    }
    if g("include_evaluation")=="附评审表"{
      page(..frame,footer:none,numbering:none,{
        ctr([中国科学技术大学学术学位研究生学位论文开题报告评审表],n:15pt)
        v(6pt)
        table(columns:(36mm,1fr),
          [姓名、学号、性别],flat([#names.join("、")　#g("student_id")　#g("gender")]),
          [所在院系、学科专业],flat([#g("school")　#g("major")]),
          [研究方向、指导教师],flat([#g("direction")　#g("advisor")]),
          [学生类别],degree,[拟撰写的学位论文题目],flat(meta.title),
          [支持论文研究的科研项目],flat(g("research_project")),
          [学位论文是否保密],flat([□ 不保密　□ 保密　密级：□ 绝密　□ 机密　□ 秘密 #parbreak()导师签字：]),
        )
        table(columns:(1fr,1fr,1.8fr,1fr),
          table.cell(colspan:4,align:center)[开题报告评审组成员名单],
          [姓名],[职称],[工作单位],[签名],..range(16).map(_=>v(4mm)),
          table.cell(colspan:4,block(width:100%,{[指导教师意见：];v(13mm);align(right,[指导教师（主导师）签字：]);align(right,[年　月　日])})),
          table.cell(colspan:4,block(width:100%,{
            [评审小组意见：];v(13mm);[□ 通过　□ 不通过 #parbreak()□ 优秀　□ 良好　□ 一般]
            align(right,[评审小组组长签字：]);align(right,[年　月　日])
          })),
        )
      })
    }
  }
}
