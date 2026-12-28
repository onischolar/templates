#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,[],(),"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.29pt
  let pitch=15.9pt
  let lead=pitch - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:524.43pt,height:737.12pt,margin:(x:52.6pt,top:64pt,bottom:64pt),
    numbering:none,header:context align(if calc.odd(here().page()){left}else{right},
      text(font:if calc.odd(here().page()){zh-serif}else{latin-serif},size:8.83pt,
        if calc.odd(here().page()){[外语界]}else{[Foreign Language World]})),
    footer:context align(if calc.odd(here().page()){left}else{right},
      text(font:latin-serif,size:8.83pt,[·#counter(page).get().first()·])))
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let full(c,fs:size,font:zh-serif,where:left,weight:"regular",gap:lead,sticky:false)=block(
    width:100%,above:gap,below:gap,sticky:sticky,align(where,{
      set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(5pt,pitch - fs),spacing:lead,justify:where==left)
      c
    }))
  let fund=not meta.is_blind and has(g("funding"))
  full([#meta.title#if fund{super("*")}],fs:19.7pt,where:center,gap:20pt,sticky:true)
  if fund{
    place(bottom,float:true,clearance:8pt,block(width:100%,{
      line(length:28%,stroke:.35pt)
      full([\* #g("funding")],fs:7.76pt,gap:0pt)
    }))
  }
  if has(s("abstract")){full([#text(font:zh-sans,weight:"bold")[提要：]#s("abstract")],fs:8.83pt,font:zh-kai,gap:8pt)}
  if meta.keywords_list.len()>0{full([#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")],
    fs:8.83pt,font:zh-kai,gap:2pt)}
  if has(g("title_en")){full(g("title_en"),fs:11pt,font:latin-serif,weight:"bold",where:center,gap:6pt,sticky:true)}
  if has(s("abstract-en")){full([#strong[Abstract:] #s("abstract-en")],fs:8.83pt,font:latin-serif,gap:2pt)}
  if meta.keywords_en_list.len()>0{full([#strong[Key words:] #meta.keywords_en_list.join("; ")],fs:8.83pt,font:latin-serif,gap:2pt)}
  if has(g("classification")) or has(g("document_code")) or has(g("article_number")){
    let items=(
      if has(g("classification")){[中图分类号：#g("classification")]},
      if has(g("document_code")){[文献标识码：#g("document_code")]},
      if has(g("article_number")){[文章编号：#g("article_number")]},
    ).filter(x=>x!=none)
    full(items.join(h(1.5em)),fs:8.83pt,gap:2pt)
  }
  if has(g("doi")){full([DOI: #g("doi")],fs:8.83pt,font:latin-serif,gap:2pt)}
  let section(..n)={
    let a=n.pos()
    if a.len()==1{[#a.first()．]}
    else{[#a.map(str).join("．") ]}
  }
  set heading(numbering:section)
  show heading:hd=>context{
    let n=if hd.numbering==none{[]}else if hd.numbering==section{section(..counter(heading).at(hd.location()))}else{[#numbering(hd.numbering,..counter(heading).at(hd.location())) ]}
    block(width:100%,sticky:true,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      pad(left:if hd.level==1{0pt}else{2em},
        text(font:if hd.level==1{zh-sans}else if hd.level==2{zh-kai}else{zh-serif},
          weight:if hd.level==1{"bold"}else{"regular"},size:size,[#n#hd.body]))
    })
  }
  show quote.where(block:true): q=>block(width:100%,inset:(x:2em),text(font:zh-kai,q.body))
  let end-counter=counter("flw-endnotes")
  let anchor(n)=label("flw-note-"+str(n))
  let circ(n)=if n <= 20{numbering("①",n)}else{str(n)}
  let note-mark(f)={
    end-counter.step()
    context{
      let n=end-counter.get().first()
      super(link(anchor(n),circ(n)))
      [#metadata((n:n,body:f.body)) <flw-endnote>]
    }
  }
  set footnote.entry(separator:none,gap:0pt,clearance:0pt,indent:0pt)
  show footnote.entry:_=>[]
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (quote,strong,emph,link,list.item,enum.item,par){has-note(c.body)}
    else{false}
  }
  let render-endnotes(c)={
    if c.func()==footnote{note-mark(c)}
    else if c.func()==[].func(){c.children.map(render-endnotes).join()}
    else if not has-note(c){c}
    else if c.func()==quote{quote(block:c.block,render-endnotes(c.body))}
    else if c.func()==par{par(render-endnotes(c.body))}
    else if c.func()==strong{strong(render-endnotes(c.body))}
    else if c.func()==emph{emph(render-endnotes(c.body))}
    else if c.func()==link{link(c.dest,render-endnotes(c.body))}
    else if c.func()==list.item{list.item(render-endnotes(c.body))}
    else if c.func()==enum.item{
      if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}
      else{enum.item(c.number,render-endnotes(c.body))}
    }
    else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else{c}
  }
  show footnote:f=>note-mark(f)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.7em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:lead,below:lead)
  show figure.caption:set text(font:zh-serif,size:8.83pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption.where(position:top):set block(sticky:true,width:100%)
  show figure.where(kind:table):set align(left)
  set table(stroke:(x,y)=>(top:.3pt,bottom:.3pt,left:if x==0{none}else{.3pt},right:none),
    align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(size:8.3pt,top-edge:8.3pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table.cell:c=>if has-note(c.body){render-endnotes(c.body)}else{c}
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  render-endnotes(s("body"))
  if has(s("appendix")){
    let app-label = [附录]
    let app = s("appendix")
    let app-number(..args) = {
      let ns = args.pos()
      if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
    }
    let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
    set heading(numbering: app-number, supplement: app-label)
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show heading.where(level: 1): h => {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
      h
    }
    show figure.where(kind: image): set figure(numbering: app-item-number)
    show figure.where(kind: table): set figure(numbering: app-item-number)
    show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
    let children = app.at("children", default: (app,))
    if not children.any(h => h.func() == heading and h.depth == 1) {
      heading(numbering: none, [#app-label A])
      counter(heading).update(1)
    }
    render-endnotes(app)
  }
  if not meta.is_blind and has(s("acknowledgements")){full([致谢：#s("acknowledgements")],fs:8.83pt)}
  context{
    let notes=query(<flw-endnote>)
    if notes.len()>0{
      full([附注],font:zh-sans,fs:9pt,where:center,weight:"bold",sticky:true)
      set text(font:zh-serif,size:8.83pt,top-edge:8.83pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5.3pt,spacing:5.3pt)
      for e in notes{
        let n=e.value.n
        [#metadata(none)#anchor(n)#link(e.location(),circ(n)) #h(.35em)#e.value.body]
        parbreak()
      }
    }
  }
  if has(s("bibliography")){
    full([参考文献],font:zh-sans,fs:9pt,where:center,weight:"bold",sticky:true)
    set text(font:zh-serif,size:8.83pt,top-edge:8.83pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt)
    render-bib(s("bib_manual"),size:8.83pt,leading:5.3pt)
    let numeric=slots.bib_entries.any(e=>e.label!=none)
    let entries=if numeric{slots.bib_entries}else{slots.bib_entries.sorted(key:e=>if e.lang=="en"{0}else if e.lang=="zh"{1}else{2})}
    let numbered=entries.enumerate().map(((i,e))=>{
      if not numeric{e.insert("label",[［#(i+1)］])}
      e
    })
    oni-bib-default(entries:numbered,mode:"hanging",hanging-indent:2.4em,leading:5.3pt)
  }
  if authors.len()>0 or (not meta.is_blind and (has(g("academic_title")) or has(g("contact")))){
    pagebreak(weak:true)
    full([作者资料],fs:15pt,font:zh-sans,where:center,weight:"bold",gap:14pt)
    full(meta.title,fs:13pt,where:center,gap:10pt)
    if has(g("title_en")){full(g("title_en"),font:latin-serif,fs:11pt,where:center)}
    for a in authors{
      full([姓名：#a.name#if has(a.at("name_en",default:"")){[（#a.name_en）]}])
      if a.affiliation_list.len()>0{full([单位：#a.affiliation_list.map(u=>u.name).dedup().join("；")])}
      if has(a.at("email",default:"")){full([邮箱：#a.email])}
    }
    if has(g("academic_title")){full([职称或职务：#g("academic_title")])}
    if has(g("contact")){full([详细通讯地址及联系方式：#g("contact")])}
  }
}
