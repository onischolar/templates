#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  let m(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in ("", none, [])
  let named = not meta.is_blind
  let en = m("manuscript_lang") == "en"
  let people = if named { meta.authors } else { () }
  let records = people.map(a=>a.affiliation_list).flatten()
  let orgs = records.map(u=>u.name).filter(has).dedup()
  let enunit(n) = {
    let found=records.find(u=>u.name==n and has(u.at("name_en",default:"")))
    if found!=none {found.name_en}
    else if en and n.match(regex("\\p{Latin}"))!=none and n.match(regex("\\p{Han}"))==none {n}
  }
  let byline(english:false) = people.map(a=>{
    let n=if english {a.at("name_en",default:"")}else{a.name}
    if english and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .’'\\-]+$"))!=none {n=a.name}
    if not english and n.clusters().len()==2 and n.match(regex("^\\p{Han}+$"))!=none {n=n.clusters().join(" ")}
    let ids=a.affiliation_list.map(u=>orgs.position(x=>x==u.name)).filter(i=>i!=none).map(i=>str(i+1)).dedup()
    if has(n) {[#n#if orgs.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false) {super("*")}]}
  }).filter(has).join(if english{[, ]}else{[，]})
  let affiliations(english:false) = orgs.enumerate().filter(((i,n))=>not english or enunit(n)!=none).map(((i,n))=>[
    #if orgs.len()>1{[#(i+1). ]}
    #if english{enunit(n)}else{n}
  ]).join(if english{[; ]}else{[；]})
  let pitch=15.6pt
  let lead=pitch - 9.5pt
  set document(title:if en and has(m("title_en")){m("title_en")}else{meta.title},author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:9.5pt,lang:if en{"en"}else{"zh"},top-edge:9.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.4pt),indent:0pt,gap:3pt,clearance:8pt)
  show footnote.entry:set text(size:9pt,font:zh-serif,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
  let private-notes=if named{(
    if has(m("received_date")){[收稿日期：#m("received_date")]},
    if has(m("funding")){[基金项目：#m("funding")]},
    if has(m("first_author_bio")){[第一作者简介：#m("first_author_bio")]},
    if has(m("corresponding_bio")){[\*通信作者简介：#m("corresponding_bio")]},
  ).filter(has)}else{()}
  let front(c,size:9pt,font:zh-serif,weight:"regular",where:left,above:4pt,below:4pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:calc.max(3pt,pitch - size),spacing:6pt,justify:where==left)
      align(where,c)
    })
  }
  let add-notes() = if private-notes.len()>0{footnote(numbering:_=>[],private-notes.join(linebreak()))}
  let zh-front(primary:false) = {
    front(meta.title,size:if primary{24pt}else{16pt},font:zh-serif,weight:if primary{"bold"}else{"regular"},where:center,sticky:true,above:10pt,below:10pt)
    if people.len()>0 {
      front([#byline()#if primary{add-notes()}],size:if primary{10.5pt}else{9.5pt},where:center,sticky:true)
    } else if primary and private-notes.len()>0 {add-notes()}
    if orgs.len()>0{front([（#affiliations()）],where:center,sticky:true)}
    if has(s("abstract")){front([#strong[摘　要：]#s("abstract")])}
    if meta.keywords_list.len()>0{front([#strong[关键词：]#meta.keywords_list.join("；")])}
  }
  let en-front(primary:false) = {
    if has(m("title_en")){front(m("title_en"),size:10.5pt,font:latin-serif,where:center,sticky:true,above:8pt,below:8pt)}
    if has(byline(english:true)) {
      front([#byline(english:true)#if primary{add-notes()}],font:latin-serif,where:center,sticky:true)
    } else if primary and private-notes.len()>0{add-notes()}
    if orgs.any(n=>enunit(n)!=none){front([(#affiliations(english:true))],font:latin-serif,where:center)}
    if has(s("abstract-en")){front([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{front([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if en{en-front(primary:true);zh-front()}else{
    zh-front(primary:true)
    if has-english-content {en-front()}
  }
  if private-notes.len()>0{counter(footnote).update(0)}
  if named and has(m("doi")){front([DOI: #m("doi")],font:latin-serif)}
  let fields=(
    if has(m("clc")){[中图分类号：#m("clc")]},
    if has(m("document_code")){[文献标志码：#m("document_code")]},
    if named and has(m("article_number")){[文章编号：#m("article_number")]},
  ).filter(has)
  if fields.len()>0{front(fields.join(h(1em)))}
  if en{
    let ef=(
      if has(m("clc")){[CLC number: #m("clc")]},
      if has(m("document_code")){[Document code: #m("document_code")]},
      if named and has(m("article_number")){[Article ID: #m("article_number")]},
    ).filter(has)
    if ef.len()>0{front(ef.join(h(1em)),font:latin-serif)}
  }
  if named and has(m("citation_cn")){front([引文格式：#m("citation_cn")])}
  if named and has(m("citation_en")){front(m("citation_en"),font:latin-serif)}
  let body=s("body")
  let hs=if body==none{()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=hs.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[Introduction])
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    if intro{n.at(0)-=1}
    numbering("1.1",..n)
  })
  show heading:set text(font:zh-serif,size:9.5pt,weight:"regular")
  show heading.where(level:1):set text(weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set block(above:pitch,below:pitch,sticky:true)
  show heading.where(level:1):it=>if intro and it.body in ([引言],[前言],[Introduction]){[]}else{it}
  set figure(numbering:"1",gap:4.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:7.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:pitch,below:pitch)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let note=if p.note!=none {
      block(width:100%,above:3pt,below:3pt,{
        set text(font:zh-serif,size:7.5pt)
        set par(first-line-indent:0pt,leading:4.5pt,justify:false)
        align(left,p.note)
      })
    }
    if p.above{p.words;p.captions;p.body;note}
    else{p.body;note;p.captions}
    p.footnotes
  })
  set table(stroke:(_,y)=>if y==0{(top:1.5pt,bottom:.75pt)},align:left+top,inset:(x:3pt,y:2.5pt))
  show table:it=>align(center,block(breakable:true,stroke:(bottom:1.5pt),it))
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if en{[Eq.]}else{[式]})
  show ref:r=>if en and r.element!=none and r.element.func()==figure and r.supplement==auto and r.element.kind in (image,table) and r.element.numbering!=none{
    let n=numbering(r.element.numbering,..r.element.counter.at(r.element.location()))
    link(r.target,[#if r.element.kind==image{[Fig.]}else{[Table]} #n])
  }else{r}
  body
  if has(s("appendix")){
    let app-label = if en { [Appendix] } else { [附录] }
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
    app
  }
  if named and has(s("acknowledgements")){front([#strong[#if en { [Acknowledgements:] } else { [致谢：] }] #s("acknowledgements")])}
  if has(m("ai_disclosure")){front([#strong[#if en { [AI use disclosure:] } else { [AIGC使用声明：] }] #m("ai_disclosure")])}
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    front(if en { [References:] } else { [参考文献：] },font:zh-serif,size:9pt,weight:"bold",above:pitch,below:6pt,sticky:true)
    set par(justify:false)
    render-bib(refs,size:7.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
}
