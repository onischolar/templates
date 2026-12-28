#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let who=names.join("、")
  let school=[安徽师范大学]
  let degree=[博士]
  let cw=(..latin-serif,..zh-serif)
  let ch=(..latin-serif,..zh-sans)
  let tx(c,size:12pt,font:cw,weight:"regular")=text(c,size:size,font:font,weight:weight)
  let title(c,size:18pt,font:cw)=align(center,tx(c,size:size,font:font,weight:"bold"))
  let paper=(paper:"a4",margin:28mm)
  let plain(c)=page(..paper,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
    c
  })
  let pb()=pagebreak(weak:true)
  set document(title:meta.title,author:names)
  set text(font:cw,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if g("output")=="extended-abstract" and has("extended-abstract"){
    set page(paper:"a4",margin:28mm,header:none,footer:none,numbering:none)
    title(meta.title);v(12pt);title([摘　要]);v(12pt);s("extended-abstract");return
  }
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  else{plain({
    align(left,tx([分类号：#g("classification")],size:12pt))
    v(20mm);title(school,size:25pt);v(8pt);title([#degree#[]学位论文],size:25pt)
    v(15mm)
    let field(a,v)=(
      tx(a,size:14pt,weight:"bold"),
      block(width:100%,stroke:(bottom:.5pt),inset:(bottom:3pt),align(center,tx(v,size:14pt))))
    let safe(k)=if blind{""}else{g(k)}
    grid(columns:(37mm,1fr),column-gutter:3mm,row-gutter:11pt,align:left+bottom,
      ..(([题　　目：],meta.title),([（英文题）：],g("title_en")),([学科、专业：],g("major")),
      ([研究方向：],g("study")),([作者姓名：],who),([导师及职称：],safe("supervisor")),
      ([论文提交日期：],g("date")),([授予学位日期：],[])).map(((a,b))=>field(a,b)).flatten())
    v(1fr);title([#school#[]学位评定委员会办公室],size:14pt);v(12mm)
  })}
  if not blind{
    if g("declaration_pdf")!=""{oni-embed-pdf-pages(g("declaration_pdf"),pages:(1,))}
    else if has("declaration"){plain(s("declaration"))}
    else{plain({
      v(20mm);title([独创性声明]);v(20mm)
      v(30mm);[论文作者签名：　　　　　　日期：]
      v(32mm);title([授权使用声明]);v(20mm)
      v(30mm);[论文作者签名：　　　　　　导师签名：　　　　　　日期：]
    })}
  }
  if not blind{
    plain({
      v(24mm);title(meta.title,size:20pt)
      v(.65fr);if who!=""{title(who,size:16pt)}
      v(.6fr);title([#school#degree#[]学位论文],size:16pt)
      if g("date")!=""{v(13mm);title(g("date"),size:14pt)}
      v(.8fr)
    })
    if g("committee_pdf")!=""{oni-embed-pdf-pages(g("committee_pdf"),pages:(1,))}
    else{plain({
      v(25mm)
      tx([本论文经答辩委员会全体委员审查，确认符合#school#degree#[]学位论文质量要求。],size:14pt)
      v(17mm)
      tx([答辩委员会签名：],size:14pt,weight:"bold")
      v(15mm);tx([主席：（工作单位、职称）],size:14pt);v(13mm);line(length:92mm,stroke:.4pt)
      v(15mm);tx([委员：],size:14pt);v(13mm);line(length:92mm,stroke:.4pt)
      v(15mm);tx([导师：],size:14pt);v(13mm);line(length:92mm,stroke:.4pt)
    })}
  }
  set heading(numbering:(..v)=>if v.pos().len()==1{[第#numbering("一",v.pos().first())章]}else{numbering("1.1",..v.pos())})
  show heading: h=>context{
    let d=h.depth
    let sz=(18pt,14pt,12pt).at(d - 1,default:12pt)
    let prefix=if h.numbering==none{[]}else{[#numbering(h.numbering,..counter(heading).at(h.location()))#box(width:1em)]}
    set par(first-line-indent:0pt,leading:20pt - sz,spacing:20pt - sz,justify:false)
    block(sticky:true,width:100%,above:10pt,below:10pt,align(if d==1{center}else{left},
      tx(prefix+h.body,size:sz,font:if d==1{cw}else{ch},weight:"bold")))
  }
  let folio(f)=context align(center,tx(counter(page).display(f),size:10.5pt,font:latin-serif))
  let node(c)=if c.func()==[].func(){c.children}else{(c,)}
  let start(t)={pb();heading(t,numbering:none)}
  {
    set page(..paper,numbering:"I",footer:folio("I"))
    counter(page).update(1)
    if has("abstract"){
      title(meta.title);v(8pt);heading([摘　要],numbering:none);s("abstract")
      if meta.keywords_list.len()>0{v(14pt);[#strong[关键词：]#meta.keywords_list.join("；")]}
      pb()
    }
    if has("extended-abstract"){
      block(width:100%,above:8pt,below:8pt,[详细摘要不随学位论文正文输出。请选择“答辩材料用详细摘要”单独导出。])
    }
    if has("abstract-en"){
      set text(font:latin-serif,lang:"en")
      if g("title_en")!=""{title(g("title_en"),font:latin-serif)}
      v(8pt);heading([ABSTRACT],numbering:none);s("abstract-en")
      if meta.keywords_en_list.len()>0{v(14pt);[#strong[KEY WORD: ]#meta.keywords_en_list.join("; ")]}
      pb()
    }
    if node(s("body")).any(x=>x.func()==heading and x.depth==1){
      title([目　录]);v(10pt)
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:4,indent:1.5em)
    }
  }
  pb()
  set page(..paper,numbering:"1",footer:folio("1"))
  counter(page).update(1)
  show figure.caption:set text(font:cw,weight:"bold",size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  {
    show heading.where(depth:1): h=>context {
      pb();let n=counter(heading).at(h.location())
      block(width:100%,below:12pt,sticky:true,title([第#numbering("一",n.first())章　#h.body]))
    }
    s("body")
  }
  
  if not blind and has("symbols"){start([符号表]);s("symbols")}
  context if not blind and g("list_figures")==true and query(figure.where(kind:image)).any(f=>f.outlined){
    start([插图清单]);outline(title:none,target:figure.where(kind:image))
  }
  context if not blind and g("list_tables")==true and query(figure.where(kind:table)).any(f=>f.outlined){
    start([表格清单]);outline(title:none,target:figure.where(kind:table))
  }
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    start([参考文献]);render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if has("appendix") {
    start([附录]);counter(heading).update(0)
    set heading(numbering:"A.1");s("appendix")
  }
  if not blind and has("publications"){start([科研成果目录]);s("publications")}
  if not blind and has("acknowledgements"){start([致谢]);s("acknowledgements")}
}
