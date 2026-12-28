#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let units=people.map(a=>a.affiliation_list).flatten()
  let origins=units.map(u=>u.name).filter(has).dedup()
  let english-unit(n)=units.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let byline(en:false)=people.map(a=>{
    let n=if en{a.at("name_en",default:"")}else{a.name}
    if en and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .’'\\-]+$"))!=none{n=a.name}
    let ns=a.affiliation_list.map(u=>origins.position(x=>x==u.name)).filter(x=>x!=none).map(i=>str(i+1)).dedup()
    if has(n){[#n#if a.at("corresponding",default:false) or (origins.len()>1 and ns.len()>0){super([#if a.at("corresponding",default:false){text("*")}#if origins.len()>1{ns.join(",")}])}]}
  }).filter(has).join([，])
  let addresses(en:false)=origins.enumerate().filter(((i,n))=>not en or english-unit(n)!=none).map(((i,n))=>[
    #if origins.len()>1{[#(i+1). ]}
    #if en{english-unit(n).name_en}else{n}
  ]).join([；])
  set document(title:meta.title,author:people.map(a=>a.name))
  let hdr=block(width:100%,{
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt)
    align(center,grid(columns:(200pt,200pt),align:center,[
      公路#if named and has(m("issue_year")){[　#m("issue_year") 年]}#if named and has(m("issue_month")){[#m("issue_month") 月]}#if named and has(m("issue_number")){[　第#m("issue_number") 期]}
    ],[#text(font:latin-serif)[HIGHWAY#if named and has(m("issue_number")){[ No.#m("issue_number")]}]]))
    v(10pt)
    line(length:100%,stroke:.75pt)
  })
  set page(paper:"a4",margin:(x:19.05mm,y:25.4mm),header:hdr,header-ascent:1.2pt,numbering:none)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
  let front(c,size:9pt,font:zh-serif,weight:"regular",where:left,indent:0pt,sticky:false,above:4pt,below:4pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:5.1pt,spacing:5.1pt,justify:where==left)
      align(where,c)
    })
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.4pt),indent:0pt,gap:3pt,clearance:7pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  let info=(
    if named and has(m("article_number")){[ #text(font:zh-strong)[文章编号：]#m("article_number")]},
    if has(m("classification")){[#text(font:zh-strong)[中图分类号：]#m("classification")]},
    if has(m("document_code")){[#text(font:zh-strong)[文献标识码：]#m("document_code")]},
  ).filter(has)
  if info.len()>0{v(11.5pt);front(info.join(h(2em)),above:4pt,below:39pt)}
  let title-notes=if named{(
    if has(m("funding")){[基金项目：#m("funding")]},
    if has(m("received_date")){[收稿日期：#m("received_date")]},
  ).filter(has)}else{()}
  front(meta.title,size:24pt,where:center,above:15pt,below:12pt,sticky:true)
  if people.len()>0{front([#byline()#if title-notes.len()>0{footnote(numbering:_=>[],title-notes.join(linebreak()))}],size:14pt,font:zh-kai,where:center,sticky:true)}
  else if title-notes.len()>0{footnote(numbering:_=>[],title-notes.join(linebreak()))}
  if title-notes.len()>0{counter(footnote).update(0)}
  if origins.len()>0{front([（#addresses()）],size:7.5pt,where:center,sticky:true,below:12pt)}
  if has(s("abstract")){front([#text(font:zh-strong)[摘　要：]#s("abstract")],indent:2em)}
  if meta.keywords_list.len()>0{front([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],indent:2em)}
  let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(m("title_en")){front(m("title_en"),size:24pt,font:latin-serif,where:center,sticky:true,above:14pt,below:12pt)}
    if has(byline(en:true)){front(byline(en:true),size:14pt,font:zh-kai,where:center,sticky:true)}
    if origins.any(n=>english-unit(n)!=none){front([（#addresses(en:true)）],size:7.5pt,font:latin-serif,where:center,below:12pt)}
    if has(s("abstract-en")){front([#strong[Abstract：]#s("abstract-en")],font:latin-serif,indent:2em)}
    if meta.keywords_en_list.len()>0{front([#strong[Key words：]#meta.keywords_en_list.join("; ")],font:latin-serif,indent:2em,below:10pt)}
  }
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong)
  show heading:set par(first-line-indent:0pt,leading:5.1pt,justify:false)
  show heading:set block(above:5.1pt,below:5.1pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set block(width:100%,sticky:true)
  show figure:set block(above:5pt,below:5pt)
  let captionline(c,font:zh-strong,bold:false,sticky:false)=block(width:100%,above:3pt,below:3pt,sticky:sticky,{
    set text(font:font,size:9pt,weight:if bold{"bold"}else{"regular"},top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,justify:false)
    align(center,c)
  })
  show: oni-figures.with(layout:p=>{
    let titles={
      p.words
      if has(p.caption){captionline(p.caption,sticky:p.above)}
      if has(p.translated){
        let label=if p.kind==table{[Table ]}else{[Fig.]}
        captionline([#label#counter(figure.where(kind:p.kind)).display("1") #p.translated],font:latin-serif,bold:p.kind==table,sticky:p.above)
      }
    }
    if p.above{titles;p.body}else{p.body;titles}
    if has(p.note){front(p.note,size:7.5pt)}
    p.footnotes
  })
  let green=rgb("#008000")
  set table(stroke:(x,y)=>(top:if y==0{1.5pt+green}else{.75pt+green},bottom:.75pt+green,left:if x>0{.75pt+green}else{none},right:none),align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){s("body")}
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
    app
  }
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    front([参考文献：],font:zh-strong,size:10.5pt,above:9pt,sticky:true)
    front([References：],font:latin-sans,size:10.5pt,sticky:true)
    set par(justify:false)
    render-bib(refs,size:9pt,leading:5.1pt,entry-spacing:5.1pt)
  }
  if named and has(m("first_author_bio")){front([作者简介：#m("first_author_bio")])}
  if named and has(m("contact")){front([作者联系信息：#m("contact")])}
}
