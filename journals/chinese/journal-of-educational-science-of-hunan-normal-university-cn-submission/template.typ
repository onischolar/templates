#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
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
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let front(c,size:12pt,font:zh-serif,weight:"regular",style:"normal",where:left,sticky:false,above:4pt,below:4pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,style:style,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
      align(where,c)
    })
  }
  set footnote(numbering:"①")
  set footnote.entry(separator:line(length:35%,stroke:.4pt),indent:0pt,gap:3pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let notices=if named{(
    if has(m("author_bio")){[作者简介：#m("author_bio")]},
    if has(m("funding")){[基金项目：#m("funding")]},
    if has(m("corresponding_bio")){[联系方式：#m("corresponding_bio")]},
  ).filter(has)}else{()}
  front([#meta.title#if notices.len()>0{footnote(numbering:_=>[],notices.join(linebreak()))}],size:18pt,font:zh-strong,weight:"bold",where:center,sticky:true,above:8pt,below:6pt)
  if people.len()>0{front(byline(),font:zh-serif,size:12pt,where:center,sticky:true)}
  if notices.len()>0{counter(footnote).update(0)}
  if orgs.len()>0{front([（#addresses()）],font:zh-serif,size:10.5pt,where:center,sticky:true)}
  if has(s("abstract")){front([#text(font:zh-strong)[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0{front([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")])}
  if has(m("classification")){front([中图分类号：#m("classification")])}
  let body = s("body")
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else{numbering("（1）",n.last())}
  })
  show heading.where(level:1):set text(font:zh-strong,size:14pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading.where(level:1):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:2):set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading.where(level:2):set block(above:6pt,below:6pt,sticky:true)
  let indented-heading(it)=context block(width:100%,inset:(left:24pt),above:6pt,below:6pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));h(.25em)}
    it.body
  })
  show heading.where(level:2):indented-heading
  show heading.where(level:3):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:3):set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading.where(level:3):set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:3):indented-heading
  let inline-heading(it)=context {
    text(font:zh-strong,size:12pt,weight:"bold",[#if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}#it.body。])
    h(.35em)
  }
  show heading.where(level:4):inline-heading
  show heading.where(level:5):inline-heading
  show heading.where(level:6):inline-heading
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"regular",top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(body){oni-run-in-headings(body,levels:(4,5,6))}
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
    oni-run-in-headings(app,levels:(4,5,6))
  }
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    front([参考文献],font:zh-strong,size:11pt,weight:"bold",sticky:true,above:8pt)
    set par(justify:false)
    render-bib(refs,size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
  let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(m("title_en")) or has(s("abstract-en")){v(9pt)}
    if has(m("title_en")){front(m("title_en"),size:15pt,font:latin-serif,weight:"bold",where:center,sticky:true,above:6pt)}
    if has(byline(en:true)){front(byline(en:true),size:12pt,font:latin-serif,weight:"bold",where:center,sticky:true)}
    if orgs.any(n=>enunit(n)!=none){front([（#addresses(en:true)）],weight:"bold",font:latin-serif,where:center)}
    if has(s("abstract-en")){front([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{front([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if named {
    let contacts=people.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if contacts.len()>0{front([电子邮箱：#contacts.join([；])],size:10.5pt)}
  }
}
