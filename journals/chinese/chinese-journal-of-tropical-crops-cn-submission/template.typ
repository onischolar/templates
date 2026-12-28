#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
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
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let units=people.map(a=>a.affiliation_list).flatten()
  let orgs=units.map(u=>u.name).filter(has).dedup()
  let enunit(n)=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let byline(en:false)=people.map(a=>{
    let n=if en{a.at("name_en",default:"")}else{a.name}
    if en and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .’'\\-]+$"))!=none{n=a.name}
    let ns=a.affiliation_list.map(u=>orgs.position(x=>x==u.name)).filter(x=>x!=none).map(i=>str(i+1)).dedup()
    if has(n){[#n#if ns.len()>0 or a.at("corresponding",default:false){super([#ns.join(",")#if a.at("corresponding",default:false){text("*")}])}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let addresses(en:false)=orgs.enumerate().filter(((i,n))=>not en or enunit(n)!=none).map(((i,n))=>[
    #[#(i+1). ]#if en{enunit(n).name_en}else{n}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:20mm,right:20mm,top:22mm,bottom:20mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  let front(c,size:9pt,font:zh-serif,weight:"regular",style:"normal",where:left,sticky:false,above:3pt,below:3pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(2pt,17pt-size),spacing:6.5pt,justify:where==left)
      align(where,c)
    })
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.4pt),indent:0pt,gap:3pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let dates=(
    if has(m("received_date")){[收稿日期：#m("received_date")]},
    if has(m("revised_date")){[修回日期：#m("revised_date")]},
    if has(m("accepted_date")){[接受日期：#m("accepted_date")]},
  ).filter(has)
  let notices=if named{(
    if dates.len()>0{dates.join(h(.8em))},
    if has(m("funding")){[基金项目：#m("funding")]},
    if has(m("first_author_bio")){[作者简介：#m("first_author_bio")]},
    if has(m("corresponding_bio")){[通信作者：#m("corresponding_bio")]},
  ).filter(has)}else{()}
  front([#meta.title#if notices.len()>0{footnote(numbering:_=>[],notices.join(linebreak()))}],size:18pt,font:zh-strong,weight:"bold",where:left,sticky:true,above:5pt,below:5pt)
  if people.len()>0{front(byline(),size:12pt,font:zh-fangsong,where:left,sticky:true)}
  if notices.len()>0{counter(footnote).update(0)}
  if orgs.len()>0{front([（#addresses()）],size:10.5pt,font:zh-kai,where:left,sticky:true)}
  if has(s("abstract")){front([#text(font:zh-strong)[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0{front([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  let codes=(
    if has(m("classification")){[中图分类号：#m("classification")]},
    if has(m("document_code")){[文献标志码：#m("document_code")]},
    if named and has(m("article_number")){[文章编号：#m("article_number")]},
    if named and has(m("doi")){[DOI：#m("doi")]},
  ).filter(has)
  if codes.len()>0{front(codes.join(h(2em)))}
  let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(m("title_en")){front(m("title_en"),size:16pt,font:latin-serif,weight:"bold",where:left,sticky:true,above:8pt)}
    if has(byline(en:true)){front(byline(en:true),font:latin-serif,where:left,sticky:true)}
    if orgs.any(n=>enunit(n)!=none){front([（#addresses(en:true)）],font:latin-serif,where:left)}
    if has(s("abstract-en")){front([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let body = s("body")
  let heads = if body == none { () } else { body.fields().at("children", default: (body,)).filter(c => c.func() == heading) }
  let first = heads.at(0, default: none)
  let intro = first != none and first.body in ([引言], [前言], [绪论])
  set heading(numbering: (..args) => {
    let n = args.pos()
    if intro {
      if n.first() == 1 and n.len() == 1 { return [] }
      n.at(0) -= 1
    }
    numbering("1.1.1", ..n)
  })
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(font:zh-kai,size:10.5pt,weight:"regular")
  show heading.where(level:1): it => if intro and it.body in ([引言], [前言], [绪论]) { [] } else { it }
  show heading:set par(first-line-indent:0pt,leading:6.5pt,justify:false)
  show heading:set block(above:6.5pt,below:6.5pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:latin-serif.slice(0,3)+zh-sans,size:9pt,weight:"regular",top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,stroke:.4pt)
  show table.cell:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(body){body}
  if has(s("appendix")){render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    front([参考文献],font:zh-strong,size:10.5pt,weight:"bold",sticky:true,above:8pt)
    set par(justify:false)
    render-bib(refs,size:9pt,leading:5pt,entry-spacing:5pt)
  }
}
