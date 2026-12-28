#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let ok(x)=x not in (none,[],[ ],"",())
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten()
  let units=raw.map(u=>u.name).filter(ok).dedup()
  let translated(u)=raw.find(x=>x.name==u and ok(x.at("name_en",default:none)))
  let no(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=authors.map(a=>{
    let name=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or translated(u)!=none)).dedup().map(no)
    if ok(name){[#name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(ok).join(if en{", "}else{[ #h(.8em)]})
  let addresses(en:false)={
    let list=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#no(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if list.len()>0{[(#list.join(if en{[；]}else{[；]}))]}
  }
  let row(c,size:10.5pt,pitch:20pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1",number-align:center,footer-descent:35%)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:17.5pt,spacing:17.5pt,justify:true)
  row(meta.title,size:18pt,pitch:27pt,weight:"bold",pos:center,below:10pt,sticky:true)
  if ok(g("subtitle")){row([——#g("subtitle")],size:14pt,pitch:21pt,weight:"bold",pos:center,below:10pt,sticky:true)}
  if ok(g("title_en")){row([（#g("title_en")）],size:18pt,pitch:27pt,font:latin-serif,weight:"bold",pos:center,below:10pt,sticky:true)}
  row(names(),font:zh-strong,pos:center,below:5pt,sticky:true)
  row(addresses(),font:zh-strong,pos:center,below:5pt)
  if ok(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join(", ")],font:latin-serif)}
  if not blind{
    if ok(g("bio")){row([#strong[作者简介：]#g("bio")])}
    if ok(g("corresponding")){row([#strong[通信作者：]#g("corresponding")])}
  }
  if ok(g("clc")) or ok(g("doc_code")){row([
    #if ok(g("clc")){[#strong[中图分类号：]#g("clc")]}
    #if ok(g("doc_code")){[#h(1em)#strong[文献标识码：]#g("doc_code")]}
  ])}
  let metadata-tail={
    if not blind{
      if ok(g("funding")){row([[基金项目：#g("funding")]],above:6pt)}
      let emails=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
      if ok(g("contact")) or ok(emails){
        row([#strong[联系方式：]#if ok(g("contact")){g("contact")}#if ok(emails){[#h(.5em)#emails]}])
      }
    }
  }
  if g("document_part")=="author-info"{
    metadata-tail
    if not blind and ok(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  }else{
    set heading(numbering:(..ns)=>{
      let nums=ns.pos()
      if nums.len()==1{numbering("一、",nums.last())}
      else if nums.len()==2{numbering("（一）",nums.last())}
      else if nums.len()==3{numbering("1.",nums.last())}
      else{numbering("(1)",nums.last())}
    })
    show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
    show heading:set par(first-line-indent:21pt,leading:17.5pt,spacing:17.5pt,justify:false)
    show heading:set block(above:17.5pt,below:17.5pt,sticky:true)
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:1):set par(first-line-indent:0pt)
    show heading.where(level:1):set align(center)
    show heading.where(level:2):set text(size:12pt)
    show heading.where(level:2):it=>pad(left:21pt,it)
    show heading.where(level:3):it=>pad(left:21pt,it)
    show heading.where(level:4):it=>context{
      [#strong[#numbering(it.numbering,..counter(heading).at(it.location())) #it.body]#h(.5em)]
    }
    set figure(numbering:"1",gap:5pt)
    show figure:set block(above:10pt,below:10pt)
    show figure.where(kind:image):set figure(supplement:[图])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(font:zh-serif,size:10pt,weight:"bold")
    show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    show figure.caption:set align(center)
    set table(stroke:.5pt,align:center+top,inset:(x:4pt,y:3pt))
    show table:set text(size:9pt)
    show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    set math.equation(numbering:"(1)",supplement:[式])
    show footnote.entry:set text(size:9pt,font:zh-serif)
    show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    let flatten-note(c)={
      if c.func()==footnote{flatten-note(c.body)}
      else if c.func()==[].func(){c.children.map(flatten-note).join()}
      else if c.func()==strong{strong(flatten-note(c.body))}
      else if c.func()==emph{emph(flatten-note(c.body))}
      else if c.func()==link{link(c.dest,flatten-note(c.body))}
      else{c}
    }
    let mark(f)={
      counter("oni-endnote").step()
      context{
        let n=counter("oni-endnote").get().first()
        super(link(label("oni-endnote-"+str(n)),str(n)))
        [#metadata((n:n,body:flatten-note(f.body))) <oni-endnote>]
      }
    }
    let has-note(c)={
      if c.func()==footnote{true}
      else if c.func()==[].func(){c.children.any(has-note)}
      else if c.func() in (list,enum){c.children.any(has-note)}
      else if c.func() in (quote,strong,emph,link,list.item,enum.item){has-note(c.body)}
      else{false}
    }
    let render-endnotes(c)={
      if c.func()==footnote{mark(c)}
      else if c.func()==heading and c.depth>=4{pad(left:21pt,c)}
      else if c.func()==[].func(){
        let xs=c.children
        let inline-at(i)=(i >= 0 and i + 3 < xs.len() and xs.at(i).func()==heading and xs.at(i).depth>=4
          and xs.at(i + 1).func()==parbreak
          and repr(xs.at(i + 2).func())=="context"
          and xs.at(i + 3).func() in (text,[].func()))
        xs.enumerate().filter(((i,x))=>not (x.func()==parbreak and inline-at(i - 1)))
          .map(((i,x))=>if inline-at(i){box(x)}else{render-endnotes(x)}).join()
      }
      else if not has-note(c){c}
      else if c.func()==quote{quote(block:c.block,render-endnotes(c.body))}
      else if c.func()==strong{strong(render-endnotes(c.body))}
      else if c.func()==emph{emph(render-endnotes(c.body))}
      else if c.func()==link{link(c.dest,render-endnotes(c.body))}
      else if c.func()==list.item{list.item(render-endnotes(c.body))}
      else if c.func()==enum.item{if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}else{enum.item(c.number,render-endnotes(c.body))}}
      else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
      else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
      else{c}
    }
    if ok(s("body")){render-endnotes(s("body"))}
    if ok(s("appendix")){render-appendix(render-endnotes(s("appendix")))}
    metadata-tail
    context{
      let notes=query(<oni-endnote>)
      if notes.len()>0 or (not blind and ok(s("acknowledgements"))){
        row([注释],size:10.5pt,weight:"bold",pos:center,above:8pt,sticky:true)
        if not blind and ok(s("acknowledgements")){row([※ #s("acknowledgements")])}
        for e in notes{
          row([#str(e.value.n). #e.value.body])
          [#metadata(none)#label("oni-endnote-"+str(e.value.n))]
        }
      }
    }
    let manual=slots.at("bib_manual",default:none)
    if ok(manual) or slots.bib_entries.len()>0{
      row([参考文献：],weight:"bold",pos:center,above:8pt,below:8pt,sticky:true)
      set par(first-line-indent:31.7pt,leading:5.25pt,spacing:5.25pt,justify:true)
      if ok(manual){manual}
      let entries=slots.bib_entries.sorted(key:e=>e.order)
      let ordered=if slots.bib_entries.any(e=>e.label!=none){slots.bib_entries}else{entries.filter(e=>e.lang=="zh")+entries.filter(e=>e.lang!="zh")}
      for e in ordered{
        if e.target!=none{[#metadata(none)#label(e.target)]}
        par(if e.label==none{e.body}else{[#e.label #e.body]})
      }
    }
  }
}
