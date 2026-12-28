#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let g(k,default:"")=meta.at(k,default:default)
  let has(k)=slots.at(k,default:[])!=[]
  let who=if blind{()}else{meta.authors}
  let cn=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let kai=(..latin-serif,..zh-kai)
  let plain(x)=if x.has("text"){x.text}else if x.has("children"){x.children.map(plain).join()}else if x.has("body"){plain(x.body)}else{""}
  let p(c,size:12pt,font:cn,weight:"regular",place:left,above:0pt,below:0pt,keep:false)=block(width:100%,sticky:keep,above:above,below:below,align(place,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,spacing:4pt,leading:4pt,justify:false)
    c
  }))
  let columns(items,indent:0pt,width:130mm,field-font:cn)=align(center,block(width:width,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    grid(columns:(32mm,1fr),row-gutter:14.2pt,column-gutter:4pt,..items.map(((k,v))=>(text(k,font:sans,weight:"bold"),block(width:100%,inset:(left:indent,bottom:3pt),stroke:(bottom:.4pt),text(v,font:field-font)))).flatten())
  }))
  let name=who.map(a=>a.name).join("、")
  let folio(fmt)=context p(counter(page).display(fmt),size:9pt,font:latin-serif,place:center)
  set document(title:meta.title,author:who.map(a=>a.name))
  set text(font:cn,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  show regex("[!-~]{56,}"):it=>it.text.clusters().chunks(11).map(s=>s.join()).join(sym.zws)
  let margins=(top:25mm,left:30mm,bottom:25mm,right:30mm)
  page(paper:"a4",margin:margins,header:none,footer:none,{
    v(24pt)
    align(center,image("assets/sdu-wordmark.jpeg",width:247pt))
    v(26pt)
    align(center,scale(x:68%,y:100%,reflow:true,box(text([毕 业 论 文（设 计）],size:62pt,font:sans,weight:"bold",tracking:-1pt))))
    v(if blind{1fr}else{34pt})
    p([论文（设计）题目：#meta.title],size:18pt,font:sans,weight:"bold",place:center,below:12pt)
    if g("title_en")!=""{p([Title: #g("title_en")],size:16pt,font:latin-serif,weight:"bold",place:center)}
    if not blind{
    set text(size:14pt)
    v(26pt)
    columns((([姓　名],name),([学　号],g("student_id")),([学　院],[环境科学与工程学院]),([专　业],g("major")),([年　级],g("cohort")),([指导教师],g("adviser"))),field-font:kai)
    v(30pt)
    p(g("submitted"),size:14pt,place:center)
    }else{v(34pt)}
  })

  let label-head(c,len:16pt,font:sans,listed:true)={
    show heading:it=>p(it.body,size:len,font:font,weight:"bold",place:center,below:6pt,keep:true)
    heading(c,numbering:none,outlined:listed)
  }
  let keywords(tag,items,font:cn,size:12pt,sep:"　")=if items.len()>0{p([#strong(tag)#h(.4em)#items.join(sep)],size:size,font:font,above:8pt)}
  set page(paper:"a4",margin:margins,header:none,footer:none,numbering:"I")
  counter(page).update(1)
  let named-sizes=(16pt,14pt,12pt,11pt)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:it=>{
    let n=it.level
    set text(font:if n==1{sans}else{sans},size:named-sizes.at(calc.min(4,n)-1),weight:"bold")
    set align(if n==1{center}else{left})
    it
  }
  if has("abstract"){
    set text(font:sans,size:12pt)
    set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true))
    label-head([摘　要],len:18pt,listed:true)
    slots.abstract
    keywords([关键词：],meta.keywords_list,size:12pt,sep:"；")
    pagebreak(weak:true)
  }
  if has("abstract-en") or g("title_en")!=""{
    set text(font:latin-serif,size:12pt,lang:"en")
    set par(leading:6pt,spacing:6pt,first-line-indent:(amount:24pt,all:true))
    if false and g("title_en")!=""{p(g("title_en"),size:16pt,weight:"bold",font:latin-serif,place:center,below:8pt,keep:true)}
    label-head([ABSTRACT],len:18pt,font:latin-serif,listed:true)
    slots.at("abstract-en",default:[])
    keywords([Key words:],meta.keywords_en_list,font:latin-serif,size:12pt,sep:", ")
    pagebreak(weak:true)
  }
  set page(paper:"a4",margin:margins,header:none,footer:folio("I"),numbering:"I",footer-descent:4mm)
  counter(page).update(1)
  label-head([目　录],len:18pt,listed:false)
  show outline.entry:it=>{
    let n=it.level
    let s=12pt
    let v=it.element
    let prefix=it.prefix()
    let b=[#text(it.body(),size:s,font:cn,weight:"regular")#h(.4em)#box(width:1fr,it.fill)#h(.4em)#it.page()]
    block(width:100%,above:0pt,below:3pt,{set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false);link(v.location(),it.indented(prefix,b))})
  }
  outline(title:none,depth:3,indent:1.25em)
  if g("lists_of_figures_tables",default:false)==true{
    pagebreak(weak:true)
    label-head([插图清单],listed:false)
    outline(title:none,target:figure.where(kind:image))
    label-head([附表清单],listed:false)
    outline(title:none,target:figure.where(kind:table))
  }
  pagebreak(weak:true)
  set page(paper:"a4",margin:margins,header:p([山东大学本科毕业论文（设计）],size:9pt,font:sans,place:center),header-ascent:4mm,footer:folio("1"),numbering:"1",footer-descent:4mm)
  counter(page).update(1)

  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  set figure.caption(separator:h(.6em))
  show figure.caption:set text(font:sans,size:10.5pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table:set text(font:sans,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:t=>{
    let first=t.children.first(default:none)
    if first!=none and first.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      block(breakable:true,table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.85pt),..first.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.85pt)))
    }else{t}
  }
  let fold(c,appendix:false)={
    let parts=if c.has("children"){c.children}else{(c,)}
    let top(x)=x.func()==heading and x.depth==1 and x.at("outlined",default:true)
    let cnseq(n)=numbering("一",n)
    let render(list,id)={
      let n(v)=if appendix{numbering("A-1",1,v)}else if true{numbering("1-1",id,v)}else{numbering("1",v)}
      if appendix and false{
        show figure.where(kind:image):set figure(numbering:n)
        show figure.where(kind:table):set figure(numbering:n)
        set math.equation(numbering:v=>[（#cnseq(v)）],number-align:right,supplement:[式])
        list.join()
      }else{
        show figure.where(kind:image):set figure(numbering:n)
        show figure.where(kind:table):set figure(numbering:n)
        set math.equation(numbering:v=>[#"（"#numbering("1",v)#"）"],number-align:right,supplement:[式])
        list.join()
      }
    }
    let left=()
    let ch=0
    for v in parts{
      if top(v) and not appendix{
        render(left,calc.max(ch,1));left=()
        ch+=1
        if true{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
        v
      }else{left.push(v)}
    }
    render(left,calc.max(ch,1))
  }
  fold(slots.body)
  if has("conclusions"){label-head([研究结论与展望]);fold(slots.conclusions)}
  if has("notes"){label-head([注释]);slots.notes}
  if slots.bibliography not in (none,[]){
    pagebreak(weak:true)
    label-head([参考文献],len:18pt)
    render-bib(slots.bibliography,size:10.5pt,leading:5.1pt,entry-spacing:5.1pt)
  }
  if not blind and has("acknowledgements"){pagebreak(weak:true);label-head([致　谢],len:18pt);slots.acknowledgements}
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
  

  if has("appendix"){pagebreak(weak:true);render-appendix(slots.appendix,bare:{label-head([附　录],len:18pt)})}
}