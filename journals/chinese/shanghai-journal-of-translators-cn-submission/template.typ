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
  }).filter(ok).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let list=units.filter(u=>not en or translated(u)!=none).map(u=>[
      #if units.len()>1{[#no(u). ]}#if en{translated(u).name_en}else{u}
    ])
    if list.len()>0{[(#list.join(if en{[；]}else{[；]}))]}
  }
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if ok(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
      align(pos,c)
    })
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,top:26mm,bottom:24mm),columns:2,numbering:"1",
    header:context {
      if counter(page).get().first()==1{
        grid(columns:(auto,1fr),align:left,text(font:zh-serif,size:9pt)[上海翻译],
          align(center,text(font:latin-serif,size:9pt,style:"italic")[Shanghai Journal of Translators]))
        line(length:100%,stroke:.5pt)
      }
    },
    footer:context {
      let n=counter(page).get().first()
      align(if calc.odd(n){right}else{left},text(size:9pt)[· #n ·])
    })
  set columns(gutter:12pt)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let front={
    row(meta.title,size:16pt,font:zh-serif,weight:"bold",pos:center,above:14pt,below:8pt,sticky:true)
    if ok(g("subtitle")){row([——#g("subtitle")],size:14pt,pos:center,below:10pt,sticky:true)}
    row(names(),size:15pt,pos:center,below:6pt,sticky:true)
    row(addresses(),size:9pt,font:zh-fangsong,pos:center,below:10pt)
    if ok(s("abstract")){
      row([#text(font:zh-strong)[［摘要］]#s("abstract")],size:9pt,font:zh-fangsong)
    }
    if meta.keywords_list.len()>0{
      row([#text(font:zh-strong)[［关键词］]#meta.keywords_list.join("；")],size:9pt,font:zh-fangsong,above:5pt)
    }
    if ok(g("clc")) or ok(g("doc_code")){
      row([
        #if ok(g("clc")){[#text(font:zh-strong)[［中图分类号］]#g("clc")]}
        #if ok(g("doc_code")){[#h(1em)#text(font:zh-strong)[［文献标识码］]#g("doc_code")]}
      ],size:9pt,font:zh-fangsong)
    }
  }
  place(top,scope:"parent",float:true,clearance:10pt,block(width:100%,front))
  set heading(numbering:(..ns)=>if ns.pos().len()==1{numbering("1.",..ns.pos())}else{numbering("1.1",..ns.pos())})
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai)
  show heading.where(level:3):set text(font:zh-fangsong)
  show heading:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure:set block(above:10pt,below:10pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  show footnote.entry:set text(size:8.5pt,font:zh-fangsong)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let circles="①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳㉑㉒㉓㉔㉕㉖㉗㉘㉙㉚㉛㉜㉝㉞㉟㊱㊲㊳㊴㊵㊶㊷㊸㊹㊺㊻㊼㊽㊾㊿".clusters()
  let circle(n)=if n<=circles.len(){circles.at(n - 1)}else{box(width:1.45em,height:1.45em,stroke:.4pt,radius:100%,align(center+horizon,text(size:.75em,str(n))))}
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
      super(link(label("oni-endnote-"+str(n)),circle(n)))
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
    else if c.func()==[].func(){c.children.map(render-endnotes).join()}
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
  if not blind and ok(s("acknowledgements")){row([致谢：#s("acknowledgements")],sticky:true)}
  context{
    let notes=query(<oni-endnote>)
    if notes.len()>0{
      row([注释：],font:zh-strong,weight:"bold",above:8pt,sticky:true)
      set text(font:zh-fangsong,size:9pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      for e in notes{
        [#grid(columns:(1.6em,1fr),align:left+top,column-gutter:3pt,circle(e.value.n),e.value.body)#label("oni-endnote-"+str(e.value.n))]
      }
    }
  }
  if ok(s("bibliography")) or slots.at("bib_entries",default:()).len()>0{
    row([参考文献：],font:zh-strong,weight:"bold",above:8pt,below:8pt,sticky:true)
    {
      set par(justify:false)
      render-bib(s("bibliography"),size:9pt,leading:5pt,hanging-indent:2em)
    }
  }
  if ok(g("title_en")){row(g("title_en"),font:latin-serif,weight:"bold",above:12pt,below:5pt,sticky:true)}
  if not blind{
    row(names(en:true),size:9pt,font:latin-serif,sticky:true)
    row(addresses(en:true),size:9pt,font:latin-serif,below:5pt)
  }
  if ok(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],size:9pt,font:latin-serif)}
  if meta.keywords_en_list.len()>0{
    row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],size:9pt,font:latin-serif,above:5pt)
  }
  if not blind{
    if ok(g("bio")){row([#text(font:zh-strong)[［作者简介］]#g("bio")],size:9pt,font:zh-fangsong,above:8pt)}
    let emails=authors.map(a=>a.at("email",default:"")).filter(ok).dedup().join("；")
    if ok(g("contact")) or ok(emails){
      row([#text(font:zh-strong)[［联系方式］]#if ok(g("contact")){g("contact")}#if ok(emails){[#h(.5em)#emails]}],size:9pt,font:zh-fangsong)
    }
    if ok(g("funding")){row([#text(font:zh-strong)[［基金项目］]#g("funding")],size:9pt,font:zh-fangsong)}
  }
}
