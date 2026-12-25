#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k, default: "") = meta.at(k, default: default)
  let s(k) = slots.at(k, default: [])
  let blind = meta.is_blind
  let names = if blind { () } else { meta.authors.map(a => a.name) }
  let d = if g("degree") == "doctor" { "博士" } else { "硕士" }
  let degree = g("discipline") + d
  let title = meta.title
  let duplex = g("duplex", default:false)
  let sheet=(paper:"a4",margin:(left:25mm,right:25mm,top:28mm,bottom:28mm))
  let new()=pagebreak(weak:true)
  let one(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let mid(c,n:22pt,f:zh-sans,w:"bold")=align(center,text(size:n,font:f,weight:w,top-edge:n,c))
  let table-fields(rows,label-width:42mm,n:14pt,f:zh-serif)={
    set text(font:f,size:n,top-edge:n)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    align(center,grid(columns:(label-width,74mm),column-gutter:4mm,row-gutter:10pt,
      ..rows.map(((label,value))=>(label,value)).flatten()))
  }
  let top-labels(english:false)={
    set text(font:if english {latin-serif}else{zh-serif},size:if english{14pt}else{12pt})
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    grid(columns:(1fr,1fr),row-gutter:8pt,
      [#if english{[Classified Index:]}else{[分类号：]} #g("class_index")],
      if not english and not blind {[密级：#g("secret")]},
      [#if english{[U.D.C.:]}else{[U D C：]} #g("udc")],
      if not english and not blind {[编号：#g("copy_number")]})
  }
  let cn(cover:false)={
    top-labels()
    v(if cover{64pt}else{43pt})
    mid(degree+"学位论文",n:18pt,f:zh-serif,w:"regular")
    v(22pt);mid(title)
    v(1fr)
    let details=((d+"研究生：",names.join("、")),("指导教师：",g("supervisor")),("学科、专业：",g("programme")))
    if blind { details=details.slice(2) }
    if not cover {
      details += (("学位级别：",degree),)
      if not blind { details += (("所在单位：",g("unit")),) }
      details += (("论文提交日期：",g("submission_date")),("论文答辩日期：",g("defense_date")),("学位授予单位：","哈尔滨工程大学"))
    }
    table-fields(details,n:if cover{15pt}else{14pt})
    if cover {v(1fr);mid([哈尔滨工程大学],n:18pt,f:zh-kai,w:"regular");v(18pt);mid(g("cover_date"),n:15pt,f:zh-serif,w:"regular")}
    v(23pt)
  }
  set document(title:title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:8.5pt,spacing:8.5pt,justify:true)
  one(cn(cover:true))
  if not blind {one(cn())}
  if g("title_en")!="" {
    one({
      top-labels(english:true);v(54pt)
      let de=g("degree_en")
      mid(if de!=""{[A Dissertation for the Degree of #de]}else{[A Dissertation]},n:18pt,f:latin-serif,w:"regular")
      v(21pt);mid(g("title_en"),f:latin-serif);v(1fr)
      let rows=if blind{()}else{((if d=="博士"{"Candidate:"}else{"Author:"},if g("author_en")!=""{g("author_en")}else{names.join(", ")}),("Supervisor:",g("supervisor_en")))}
      rows += (("Academic Degree Applied for:",de),("Specialty:",g("programme_en")),("Date of Submission:",g("submission_date_en")),("Date of Oral Examination:",g("defense_date_en")),("University:","Harbin Engineering University"))
      table-fields(rows,label-width:55mm,n:12pt,f:latin-serif);v(1fr)
    })
  }
  if not blind and g("declaration_pdf") != "" {
    oni-embed-pdf-pages(g("declaration_pdf"),pages:range(1,int(g("declaration_pages",default:1))+1))
  } else if not blind {
    one({
      mid([哈尔滨工程大学],n:18pt);mid([学位论文原创性声明],n:18pt);v(13pt)
      [本人郑重声明：本论文的所有工作，是在导师的指导下，由作者本人独立完成的。有关观点、方法、数据和文献的引用已在文中指出，并与参考文献相对应。本论文在撰写过程中，所有由人工智能技术辅助生成的内容，作者均已明确标注，并对其真实性、准确性及合规性承担最终责任。论文中所有研究设计、数据分析、核心观点、结论及创新性研究成果均为作者独立思考完成，不存在将人工智能技术或工具标注为作者或完成人的情况。除文中已注明引用的内容外，本论文不包含任何其他个人或集体已经公开发表的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(12pt);[作者（签字）：　　　　　　　　　　　日期：　年　月　日]
      v(24pt);mid([哈尔滨工程大学],n:18pt);mid([学位论文授权使用声明],n:18pt);v(13pt)
      [本人完全了解学校保护知识产权的有关规定，即研究生在校攻读学位期间论文工作的知识产权属于哈尔滨工程大学。哈尔滨工程大学有权保留并向国家有关部门或机构送交论文的复印件。本人允许哈尔滨工程大学将论文的部分或全部内容编入有关数据库进行检索，可采用影印、缩印或扫描等复制手段保存和汇编本学位论文，可以公布论文的全部内容。同时本人保证毕业后结合学位论文研究课题再撰写的论文一律注明作者第一署名单位为哈尔滨工程大学。涉密学位论文待解密后适用本声明。]
      parbreak()
      [本论文（□在授予学位后即可　□在授予学位24个月（含）后　□全部内容在授予学位　个月后【限填24个月以上，须学校审批】　□部分内容在授予学位　个月后【须学校审批】　□解密后）由哈尔滨工程大学送交有关部门进行保存汇编、公布使用等。]
      v(12pt)
      align(center,grid(columns:(1fr,1fr),row-gutter:7pt,
        [作者（签字）：],[导师（签字）：],[日期：　年　月　日],[日期：　年　月　日]))
    })
  }
  let marker(c)=[#metadata(c)<heu-chapter>]
  let header=context {
    let pn=here().page()
    let c=query(<heu-chapter>).filter(m=>m.location().page()<=pn).at(-1,default:none)
    let h=if duplex and calc.odd(pn) {if c==none {title}else{c.value}}else{[哈尔滨工程大学#(d+"学位论文")]}
    mid(h,n:10.5pt,f:zh-serif,w:"regular")
    line(length:100%,stroke:.5mm);v(.3mm);line(length:100%,stroke:.8mm)
  }
  let folio=context mid(counter(page).display("1"),n:10.5pt,f:zh-serif,w:"regular")
  set page(..sheet,header:header,header-ascent:4mm,footer:none,numbering:none)
  let abstract(k,t,font,keys,tag,sep)=if s(k)!=[]{
    if k=="abstract-en"{new()}
    set text(font:font)
    mid(t,f:if k=="abstract-en"{latin-serif}else{zh-sans});v(20.5pt)
    s(k)
    if keys.len()>0 {v(20.5pt);set par(first-line-indent:0pt);[#strong(tag) #keys.join(sep)]}
  }
  abstract("abstract",[摘　要],zh-serif,meta.keywords_list,[关键词：],"；")
  abstract("abstract-en",[Abstract],latin-serif,meta.keywords_en_list,[Keywords: ],"; ")
  let parts(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(c)=c.func()==heading and c.at("depth",default:1)==1
  let body=parts(slots.body)
  let end-labels=([结论],[参考文献],[致谢],[个人简历],[附录],[索引])
  let original-heading(x,body,level:none,numbering:none)={
    let fields=x.fields()
    let tag=fields.remove("label",default:none)
    let old-depth=fields.remove("depth",default:none)
    let old-body=fields.remove("body")
    fields.insert("level",if level==none{x.depth}else{level})
    fields.insert("numbering",numbering)
    let hd=heading(..fields,body)
    if tag!=none{[#hd#tag]}else{hd}
  }

  set heading(numbering:(..args)=>{let ns=args.pos();if ns.len()==1{[第#ns.first()章　]}else{numbering("1.1",..ns)}})
  show heading:set text(font:zh-sans,size:12pt,top-edge:12pt)
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:18pt,top-edge:18pt)
  show heading.where(level:1):set block(above:0pt,below:18pt,sticky:true)
  show heading.where(level:2):set text(size:15pt,top-edge:15pt)
  show heading.where(level:3):set text(size:14pt,top-edge:14pt)
  if body.any(root) {
    new();mid([目　录]);v(18pt)
    show outline.entry.where(level:1):set text(font:zh-sans,weight:"bold")
    outline(title:none,depth:3,indent:1em)
  }
  if g("list_figures",default:false) {new();mid([插图清单]);v(18pt);outline(title:none,target:figure.where(kind:image))}
  if g("list_tables",default:false) {new();mid([附表清单]);v(18pt);outline(title:none,target:figure.where(kind:table))}
  set page(footer:folio,footer-descent:8mm,numbering:"1")
  counter(page).update(1)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and f.numbering!=none and not t.children.any(c=>c.func()==table.hline){
        let continued=context if here().page()>f.location().page(){block(width:100%,inset:(bottom:5pt),{
          let n=counter(figure.where(kind:table)).at(f.location()).first()
          align(right,[表#numbering(f.numbering,n)（续表）])
        })}
        table(columns:t.columns,align:t.align,stroke:none,
          table.header(table.cell(colspan:t.columns.len(),inset:0pt,continued),table.hline(stroke:1.2pt),..h.children,table.hline(stroke:.5pt)),
          ..t.children.slice(1),table.hline(stroke:1.2pt))
      }else{t}
    }
    f
  }
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set text(size:10.5pt)
  show table:set text(size:10.5pt)
  set figure.caption(separator:h(1em))
  set footnote(numbering:n=>[#n)])
  show footnote.entry:set text(size:10.5pt)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let nums(c,k,app:false)={
    set figure(numbering:n=>numbering(if app{"A1"}else{"1.1"},calc.max(k,1),n))
    set math.equation(numbering:n=>[(#numbering(if app{"A1"}else{"1-1"},calc.max(k,1),n))],supplement:[式])
    c
  }
  let section(t,c)={new();marker(title);heading(t,numbering:none);c}
  let count=0
  for c in body {
    if root(c) {
      if count>0 {new()}
      if c.body in end-labels {marker(title);{set heading(numbering:none);c}}
      else {count+=1;reset();marker([第#(count)章　#c.body]);c}
    } else {nums(c,count)}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{section([参考文献],render-bib(slots.bibliography,size:12pt,leading:8.5pt,entry-spacing:8.5pt))}
  if not blind and s("publications")!=[]{section([攻读#(d+"学位期间发表的论文和取得的科研成果")],s("publications"))}
  if not blind and s("acknowledgements")!=[]{section([致谢],s("acknowledgements"))}
  if not blind and s("vita")!=[]{section([个人简历],s("vita"))}
  if s("appendix")!=[]{
    section([附录],{
      let n=0
      for c in parts(s("appendix")){
        if root(c){if n>0{new()};n+=1;reset();original-heading(c,[附录 #numbering("A",n)　#c.body],level:2)}
        else{nums(c,n,app:true)}
      }
    })
  }
  if s("index")!=[]{section([索引],s("index"))}
}
