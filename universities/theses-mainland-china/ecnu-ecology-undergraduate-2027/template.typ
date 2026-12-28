#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let duplex=not g("single_sided",d:false)
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let margin=(left:30mm,right:25mm,top:25mm,bottom:20mm)
  let center-text(it,size:12pt,font:zh-sans,weight:"regular")=align(center,text(it,size:size,font:font,weight:weight))
  let new()=pagebreak(weak:true)
  let split()=if duplex{pagebreak(to:"odd",weak:true)}else{new()}
  let leaf(it)=page(paper:"a4",margin:margin,header:none,footer:none,it)
  let send(k)=if not blind and g(k)!="" {
    if k=="evaluation_pdf" {split()}else{new()}
    set page(paper:"a4",margin:margin,numbering:none,header:none,footer:none)
    let n=calc.max(1,calc.floor(g(k+"_pages",d:1)))
    for i in range(1,n+1) {
      if i>1 {split()}
      oni-embed-pdf-pages(g(k),pages:(i,))
    }
    if k!="evaluation_pdf" {split()}
  }
  set document(title:meta.title,author:names)
  set text(size:12pt,font:zh-serif,top-edge:12pt,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  send("outer_cover_pdf")
  send("proposal_pdf")
  send("midterm_pdf")
  leaf({
    set text(top-edge:.86em,bottom-edge:.14em)
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    grid(columns:(1fr,auto),text(if g("cohort")==""{[本科生学士学位论文]}else{[#g("cohort")届本科生学士学位论文]},size:14pt),text([学校代码：10269],size:14pt))
    v(.46fr)
    align(center,image("assets/school-cover-mark.png",width:114mm))
    v(.45fr)
    align(center,block(width:100%,{
      let title-field(label,value,font)=if value!="" {
        grid(columns:(20mm,1fr),column-gutter:3mm,align:left+horizon,
          text(label,font:font,size:14pt),block(width:100%,inset:(bottom:2pt),stroke:(bottom:.6pt),text(value,size:26pt,font:font)))
      }
      title-field([题目],meta.title,zh-serif)
      if g("title_en")!=""{v(7pt);title-field([Title],g("title_en"),latin-serif)}
    }))
    v(.42fr)
    let fields=(("姓　名",if names.len()>0{names.join("、")}else{""}),("学　号",g("student_id")),("学　院",g("school")),("专　业",g("major")),
      ("班　级",g("class_group")),("指导教师",g("supervisor")),("职　称",g("supervisor_title"))).filter(x=>x.last()!="")
    if not blind and fields.len()>0 {
      set text(size:14pt)
      align(center,move(dx:-10.8pt,block(width:107mm,grid(columns:(28mm,1fr),align:(right+top,left+top),row-gutter:4pt,column-gutter:2mm,
        ..fields.map(((a,b))=>([#a：],block(width:100%,inset:(bottom:1pt),stroke:(bottom:.5pt),b))).flatten()))))
    }
    v(.58fr)
    if g("submitted")!="" and not blind {center-text(g("submitted"),size:14pt,font:zh-serif)}
  })
  if not blind and g("integrity_pdf")!="" {split();send("integrity_pdf")}
  if duplex {split()}
  set page(paper:"a4",margin:margin,header:none,footer:none)
  let numbering-science(..a)={let t=a.pos(); if t.len()==1 {numbering("1、",t.last())}
    else if t.len()==5 {numbering("1）",t.last())}else{numbering("1.1",..t)}}
  let numbering-english(..a)={
    let t=a.pos()
    numbering(("A.","（A）","a.","（a）","a）").at(t.len()-1,default:"a."),t.last())
  }
  set heading(numbering:if meta.is_cjk {numbering-science}else{numbering-english})
  show heading:set text(size:12pt,font:if meta.is_cjk{zh-sans}else{latin-serif},weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(sticky:true,above:11pt,below:7pt)
  for i in (3,4,5) {show heading.where(level:i):set block(inset:(left:1em))}
  let catalogue(title,list)={
    center-text(title,weight:"bold")
    {
      set text(size:12pt,font:zh-serif)
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
      show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
        #it.body() #box(width:1fr,it.fill) #it.page()
      ]))
      list
    }
  }
  let doc=slots.body
  let bodies=if doc.func()==[].func(){doc.children}else{(doc,)}
  let titlepage=slots.bibliography!=none and slots.bibliography!=[]
  if bodies.any(x=>x.func()==heading) or "abstract" in slots or "abstract-en" in slots or titlepage {
    catalogue([目录],outline(title:none,depth:2,indent:1.5em))
    context {
      if query(figure.where(kind:image)).len()>0 {new();catalogue([插图目录],outline(target:figure.where(kind:image),title:none))}
      if query(figure.where(kind:table)).len()>0 {new();catalogue([表格目录],outline(target:figure.where(kind:table),title:none))}
    }
    split()
  }
  let header={
    set text(size:9pt,font:zh-serif)
    set par(first-line-indent:0pt)
    [华东师范大学#g("cohort")本科毕业论文/设计]
    line(length:100%,stroke:.45pt)
  }
  let sect(c)=heading(c,numbering:none)
  let footer(f)=context center-text(counter(page).display(f),size:9pt,font:latin-serif)
  let summary(c,title,body,words,english:false)={
    let font=if english{latin-serif}else{zh-serif}
    if title!="" {center-text(title,size:15pt,font:if english{latin-serif}else{zh-sans},weight:"bold");v(8pt)}
    {
      show heading:set align(center)
      show heading:set text(size:15pt,font:if english{latin-serif}else{zh-sans})
      heading(c,numbering:none,level:1)
    }
    set text(size:10.5pt,font:font,top-edge:10.5pt,bottom-edge:0pt,lang:if english{"en"}else{"zh"})
    set par(leading:5.25pt,spacing:5.25pt)
    body
    if words.len()>0 {v(20pt);block({set par(first-line-indent:0pt);strong(if english{[Keywords: ]}else{[关键词：]});words.join(if english{", "}else{"，"})})}
  }
  if "abstract" in slots or "abstract-en" in slots {
    set page(numbering:"I",header:header,footer:footer("I"))
    counter(page).update(1)
    if "abstract" in slots {summary([摘要],meta.title,slots.abstract,meta.keywords_list)}
    if "abstract-en" in slots {new();summary([Abstract],g("title_en"),slots.at("abstract-en"),meta.keywords_en_list,english:true)}
    new()
  }
  set page(numbering:"1",header:header,footer:footer("1"))
  counter(page).update(1)
  counter(heading).update(0)
  set footnote(numbering:n=>numbering("[1]",n))
  show footnote.entry:set text(size:9pt,font:zh-serif)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):set align(center)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:10.5pt,font:zh-serif)
  show table:set par(first-line-indent:0pt,leading:4pt)
  set table(stroke:none,align:center+horizon)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.first()
      if h.func()==table.header and not t.children.any(x=>x.func()==table.hline) {
        table(columns:t.columns,align:t.align,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),
          ..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    let cs=if f.body.func()==[].func(){f.body.children}else{()}
    if cs.len()==2 and cs.first().func()==table {
      block(breakable:true,{if f.caption!=none{f.caption};cs.last();cs.first()})
    }else{f}
  }
  set math.equation(numbering:"(1)",supplement:[式])
  let emit(run,chapter)=if run.len()>0 {
    set figure(numbering:n=>[#chapter－#n])
    run.join()
  }
  let run=()
  let chapter=0
  for x in bodies {
    if x.func()==heading and x.depth==1 and x.at("outlined",default:true) {
      emit(run,calc.max(1,chapter))
      run=()
      new()
      chapter+=1
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      x
    }else{run.push(x)}
  }
  emit(run,calc.max(1,chapter))
  if titlepage {new();sect([参考文献]);render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots {pagebreak(weak:true);render-appendix(slots.appendix, bare:{new();sect([附录])})}
  if not blind and "acknowledgements" in slots {new();sect([致谢]);slots.acknowledgements}
  send("evaluation_pdf")
}
