#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors.map(a=>a.name)}else{()}
 let val(k,private:false)={let x=meta.at(k,default:none);if x==none or (private and not named) {""}else{str(x)}}
 let kind=val("ai_use_status",private:true)
 let yes=kind=="used"
 let no=kind=="unused"
 let face=zh-fangsong
 let txt(x,s:12pt,b:false)=text(font:face,size:s,weight:if b {"bold"}else{"regular"},top-edge:s,bottom-edge:0pt,[#x])
 let min-cell(x)=grid(columns:(1fr,0pt),align:center+horizon,x,box(width:0pt,height:37.7pt))
 let full(w,x)=table.cell(colspan:w,x)
 let lock(x)=block(breakable:false,x)
 let signed(label)=align(center,txt([#label：#box(width:83pt,baseline:1.5pt,line(length:83pt,stroke:.55pt))　日期：#h(45pt)]))
 let form(x)=block(above:0pt,below:0pt,breakable:true,x)
 let width=if no {481.9pt}else{491.8pt}
 let prefix=if yes {[附件5-1]}else if no {[附件5-2]}else{[]}
 set document(title:meta.title,author:authors)
 set page(paper:"a4",margin:(left:(595.28pt-width)/2,right:(595.28pt-width)/2,top:60.7pt,bottom:58.3pt),header:none,footer:none,numbering:none)
 set text(font:face,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
 set par(first-line-indent:0pt,leading:19.2pt,spacing:19.2pt)
 pad(left:23pt,block(above:0pt,below:0pt,txt(prefix,s:18pt,b:true)))
 v(13.2pt)
 align(center,block(above:0pt,below:0pt,txt([华南农业大学毕业论文（设计）],s:18pt,b:true)))
 v(13.2pt)
 align(center,block(above:0pt,below:0pt,txt([AI 工具使用情况说明表#(if yes {[（已使用 AI 工具）]}else if no {[（未使用 AI 工具）]}else {[]})],s:18pt,b:true)))
 v(5.2pt)
 let stroke=.5pt
 let id-label=if no {[基本#linebreak()信息]}else{[基本信#linebreak()息]}
 let metadata-cols=if no {(48pt,107.3pt,131.4pt,104.6pt,90.6pt)}else{(49pt,109.5pt,134.2pt,106.7pt,92.4pt)}
 form(table(columns:metadata-cols,align:center+horizon,stroke:stroke,inset:(x:4pt,y:0pt),
  table.cell(rowspan:4,txt(id-label)),min-cell(txt([学生姓名])),txt(authors.join("、")),txt([学号]),txt(val("student_id",private:true)),
  min-cell(txt([学生所在学院])),txt(val("college",private:true)),txt([专业]),txt(val("major",private:true)),
  min-cell(txt([论文题目])),full(3,txt(meta.title)),
  min-cell(txt([指导教师])),full(3,txt(val("advisor",private:true))),
 ))
 if yes {
  let tools=val("tool_entries",private:true).split("\n").filter(x=>x!="")
  let n=calc.max(3,tools.len())
  let entries=range(n).fold((),(acc,i)=>{
   let data=tools.at(i,default:"").split("|")
   acc+(min-cell(txt(str(i+1))),txt(data.at(0,default:"")),txt(data.at(1,default:"")),txt(data.slice(calc.min(2,data.len())).join("|")))
  })
  let headings=(txt([序#linebreak()号]),txt([工具名称及#linebreak()版本]),txt([使用范围（如文献检#linebreak()索、图表制作等）]),txt([生成内容描述（具体章节/部分）]))
  let note=[填写说明：#linebreak()
   1．请详细描述 AI 工具生成的具体内容及在论文中的位置（如“摘要第 2 段”“图 3-1 辅助设计”）；#linebreak()
   2．涉及数据计算或图表生成的，需注明工具名称及版本（如“Python + Matplotlib”）。]
  let note-cell=table.cell(colspan:4,align:left+top,inset:(x:6.5pt,y:5.6pt),grid(columns:(1fr,0pt),align:top+left,txt(note),box(height:151pt,width:0pt)))
  let widths=(49pt,29.9pt,79.6pt,134.2pt,199.1pt)
  let section=[AI 工#linebreak()具使用#linebreak()情况说#linebreak()明]
  if n==3 {
   form(table(columns:widths,rows:(68.9pt,),align:center+horizon,stroke:stroke,inset:(x:4pt,y:0pt),
    table.cell(rowspan:4,txt(section)),..headings,..entries))
   form(table(columns:widths,align:center+horizon,stroke:stroke,inset:0pt,[],note-cell))
  } else {
   let data=range(n).fold((),(acc,i)=>acc+([],)+entries.slice(i*4,(i+1)*4))
   form(table(columns:widths,align:center+horizon,stroke:stroke,inset:(x:4pt,y:0pt),
    table.header(repeat:true,txt(section),..headings),..data,[],note-cell))
  }
 }
 if yes or no {
  let statement=if yes {[本人已如实填写毕业设计（论文）写作中 AI 工具使用情况，所有生成内容均经过人工核查与修改。论文核心内容（如研究设计、数据分析、结论等）均为原创，未使用 AI 工具生成。违反本声明所产生的一切责任与后果，由本人独立承担。]}else{[本人毕业设计（论文）写作未使用任何 AI 工具。违反本声明所产生的一切责任与后果，由本人独立承担。]}
  form(table(columns:(metadata-cols.first(),1fr),align:left+horizon,stroke:stroke,inset:(x:6.5pt,y:6.5pt),
   align(center,txt(if yes {[承诺声#linebreak()明]}else{[承诺#linebreak()声明]})),
   table.cell(breakable:true,block(breakable:true)[#pad(left:21pt,txt([本人承诺：]))#parbreak()#pad(left:21pt,txt(statement))#v(52pt)#lock(signed([学生签字]))#v(31pt)]),
   align(center,txt(if yes {[指导教#linebreak()师审核#linebreak()意见]}else{[指导#linebreak()教师#linebreak()审核#linebreak()意见]})),
   table.cell(block(breakable:false)[#pad(left:34pt,if meta.at("review_verified",default:false)==true and named {txt([已对 AI 工具使用情况进行审核确认。])}else {box(height:12pt)})#v(51pt)#signed([指导教师签字])#v(25pt)]),
  ))
 }
 if slots.body!=[] or (slots.bibliography not in (none,[])) or ("appendix" in slots and slots.appendix!=[]) {
  if yes or no {pagebreak(weak:true)}else{v(10pt)}
  set text(font:(..latin-serif,..zh-serif).dedup(),size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt)
  show raw.where(block:true):oni-raw-block
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  set heading(numbering:"1.1")
  set math.equation(numbering:"(1)")
  slots.body
  if (slots.bibliography not in (none,[])) {
   block(sticky:true,txt([参考文献],b:true))
   render-bib(slots.at("bib_manual", default: none), leading: 5pt, entry-spacing: 5pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5pt,entry-spacing:5pt)}
  }
  if "appendix" in slots {slots.appendix}
 }
}
