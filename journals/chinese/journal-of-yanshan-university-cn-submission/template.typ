#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let filled(v) = v not in (none, "", [], [ ])
  let field(k) = meta.at(k, default:"")
  let section(k) = slots.at(k, default:none)
  let authors = if meta.is_blind {()} else {meta.authors}
  let units = authors.map(a => a.at("affiliation_list",default:())).flatten()
  let orgs = units.map(u => u.name).filter(filled).dedup()
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"a4", margin:(x:25mm,y:25mm), numbering:"1", number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let front(x, size:11pt, font:zh-serif, weight:"regular", pos:center, after:6pt, sticky:false)=block(width:100%,below:after,sticky:sticky,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
    align(pos,x)
  })
  let author-line(en:false)=authors.map(a=>{
    let latin=a.at("name_en",default:"")
    if en and filled(latin){latin}else{a.name}
    let nums=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in orgs).dedup().map(u=>str(orgs.position(x=>x==u)+1))
    if orgs.len()>1 and nums.len()>0{super(nums.join(","))}
    if a.at("corresponding",default:false){super(text("*"))}
  }).join(if en{", "}else{"，"})
  let affiliation-line(en:false)={
    let out=()
    for (i,n) in orgs.enumerate(){
      let pair=units.find(u=>u.name==n and filled(u.at("name_en",default:"")))
      let v=if en {if pair!=none{pair.name_en}} else {n}
      if filled(v){out.push(if orgs.len()>1{[#(i+1). #v]}else{v})}
    }
    out.join(if en{"; "}else{"；"})
  }
  front(meta.title,size:20pt,font:zh-strong,weight:"bold",after:10pt,sticky:true)
  if authors.len()>0{
    front(author-line(),size:13pt,font:zh-kai,sticky:true)
    if filled(affiliation-line()){front([（#affiliation-line()）],size:10pt,after:10pt)}
  }
  if filled(section("abstract")){
    front([#strong[摘　要：]#section("abstract")],pos:left,sticky:meta.keywords_list.len()>0)
  }
  if meta.keywords_list.len()>0{
    front([#strong[关键词：]#meta.keywords_list.join("；")],pos:left)
  }
  let codes=()
  for (key,label) in (("clc","中图分类号："),("document_code","文献标识码：")){
    if filled(field(key)){codes.push([#strong(label)#field(key)])}
  }
  if codes.len()>0{front(codes.join(h(2em)),size:10pt,pos:left)}
  if filled(field("title_en")) or filled(section("abstract-en")) or meta.keywords_en_list.len()>0{
    if filled(field("title_en")){front(field("title_en"),font:latin-serif,size:15pt,weight:"bold",sticky:true)}
    if authors.len()>0{
      front(author-line(en:true),font:latin-serif,size:11pt,sticky:true)
      if filled(affiliation-line(en:true)){front([( #affiliation-line(en:true) )],font:latin-serif,size:10pt)}
    }
    if filled(section("abstract-en")){front([#strong[Abstract: ]#section("abstract-en")],font:latin-serif,pos:left,sticky:meta.keywords_en_list.len()>0)}
    if meta.keywords_en_list.len()>0{front([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif,pos:left,after:12pt)}
  }
  if not meta.is_blind{
    let note-items=(("received_date","收稿日期："),("revised_date","修回日期："),("funding","基金项目："),("author_bio","第一作者简介："),("corresponding_info","通信作者简介：")).filter(x=>filled(field(x.first())))
    if note-items.len()>0{
      let footer=block(width:100%,{
        line(length:30%,stroke:.5pt)
        set text(size:9pt)
        set par(first-line-indent:0pt,leading:5pt,spacing:4pt,justify:false)
        for (k,l) in note-items{[#strong(l)#field(k)];parbreak()}
      })
      context{if measure(footer,width:160mm).height < 50mm{place(bottom,float:true,clearance:8pt,footer)}else{footer}}
    }
  }
  set heading(numbering:"1.1")
  show heading:set align(left)
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(weight:"bold",size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(above:9pt,below:7pt,sticky:true)
  show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  set figure(numbering:"1")
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    p.words
    if p.kind==table{
      block(width:100%,below:7pt,sticky:true,align(center,p.captions))
      align(center,p.body)
    }else{
      align(center,p.body)
      align(center,p.captions)
    }
    if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
    p.footnotes
  })
  set math.equation(numbering:"(1)",number-align:end)
  if filled(section("body")){section("body")}
  if filled(section("appendix")){
    let app-label = [附录]
    let app = section("appendix")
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
    app
  }
  if not meta.is_blind and filled(section("acknowledgements")){heading(numbering:none)[致谢];section("acknowledgements")}
  if filled(section("bibliography")){
    front([参考文献：],font:zh-strong,size:12pt,weight:"bold",pos:left,sticky:true)
    {set par(justify:false);render-bib(section("bibliography"),size:10pt,leading:4pt,entry-spacing:5pt)}
  }
  if not meta.is_blind and filled(field("contact_address")){front([#strong[联系方式：]#field("contact_address")],size:9pt,pos:left)}
}
