#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let face=(..latin-serif,..zh-serif)
  let paper=(paper:"a4",margin:(x:25mm,top:30.48mm,bottom:25mm))
  let tx(c,size:13pt,font:face,w:"regular")=text(c,size:size,font:font,weight:w)
  let field(c)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.6pt),c)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let headings=nodes(slots.body).any(c=>c.func()==heading)
  let running=block(width:100%,{
    align(center,text([华 中 科 技 大 学 课 程 设 计 报 告],font:zh-kai,size:15pt,fill:rgb("#c00000")))
    v(3mm);line(length:100%,stroke:.5pt+blue);v(.4mm);line(length:100%,stroke:.5pt+blue)
  })
  let folio(f)=context grid(columns:(1fr,auto,1fr),column-gutter:3mm,align:center+horizon,
     align(left,line(length:100%,stroke:.4pt)),tx(counter(page).display(f),size:10.5pt),align(right,line(length:100%,stroke:.4pt)))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  if not blind{
    page(..paper,header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      align(center,image("university.png",height:16.1mm));v(15mm)
      align(center,tx([课 程 设 计 报 告],size:40pt,w:"bold"));v(8mm)
      grid(columns:(26mm,1fr),align:left+bottom,
        tx([题目：],size:22pt,font:zh-sans,w:"bold"),field(tx(meta.title,size:22pt,w:"bold")))
      v(1fr)
      align(center,grid(columns:(40mm,75mm),row-gutter:9pt,align:left+horizon,
        ..(([课程名称],g("course")),([专业班级],g("class_name")),([学　　号],g("student_id")),([姓　　名],names.join("、")),([指导教师],g("instructor")),([报告日期],g("date"))).map(((k,v))=>(tx(k,size:18pt,w:"bold"),field(tx(v,size:18pt,w:"bold")))).flatten()))
      v(14mm);align(center,tx([计算机科学与技术学院],size:16pt,font:zh-fangsong,w:"bold"))
    })
  }
  set text(font:face,size:13pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5pt,spacing:5pt,justify:true)
  set heading(numbering:"1.1")
  show heading:hd=>{
    let d=hd.level
    let c=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(.45em)#hd.body]}
    block(width:100%,above:8pt,below:6pt,sticky:true,{
      set par(first-line-indent:0pt)
      align(if d==1{center}else{left},tx(c,size:(18pt,14pt,12pt).at(d - 1,default:12pt),font:zh-sans,w:"bold"))
    })
  }
  if headings{
    set page(..paper,header:if blind{none}else{running},header-ascent:10mm,footer:folio("I"),numbering:none)
    counter(page).update(1)
    align(center,tx([目　　录],size:16pt,font:zh-sans,w:"bold"));v(10pt)
    show outline.entry.where(level:1):set text(size:14pt,font:zh-sans,weight:"bold")
    show outline.entry.where(level:2):set text(size:12pt,font:face)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    let depth=meta.at("toc_depth",default:2)
    outline(title:none,depth:if depth==none{2}else{int(depth)},indent:2em)
  }
  set page(..paper,header:if blind{none}else{running},header-ascent:10mm,footer:folio("1"),numbering:none)
  counter(page).update(1)
  let cap-number(i)=context{
    let h=counter(heading).get()
    if h.len()>=2{numbering("1-1-1",h.first(),h.at(1),i)}
    else if h.len()==1{numbering("1-1",h.first(),i)}else{str(i)}
  }
  show figure.where(kind:table):set figure(supplement:[表],numbering:cap-number)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图],numbering:cap-number)
  show figure.caption:set text(font:face,size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if "abstract" in slots{heading([摘要],numbering:none);slots.abstract}
  if "abstract-en" in slots{heading([Abstract],numbering:none);slots.at("abstract-en")}
  if blind{align(center,tx(meta.title,size:18pt,font:zh-sans,w:"bold"))}
  slots.body
  if slots.bibliography not in (none,[]){heading([参考文献],numbering:none);render-bib(slots.bibliography)}
  if "appendix" in slots{
    counter(heading).update(0);set heading(numbering:"A.1")
    if not nodes(slots.appendix).any(c=>c.func()==heading){heading([附录 A],numbering:none)}
    slots.appendix
  }
  if not blind and "acknowledgements" in slots{heading([致谢],numbering:none);slots.acknowledgements}
}
