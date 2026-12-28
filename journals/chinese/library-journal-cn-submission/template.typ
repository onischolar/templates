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
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(v)=v not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all=authors.map(a=>a.affiliation_list).flatten()
  let units=all.map(u=>u.name).filter(has).dedup()
  let id(u)=str(units.position(v=>v==u)+1)
  let english(u)=all.find(v=>v.name==u and has(v.at("name_en",default:"")))
  let names(trans:false)=authors.map(a=>{
    let n=a.at(if trans{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(v=>v in units and (not trans or english(v)!=none)).dedup().map(id)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if trans{", "}else{"　"})
  let addr(trans:false)=units.filter(u=>not trans or english(u)!=none).map(u=>[#if units.len()>1{[#id(u). ]}#if trans{english(u).name_en}else{u}])
  let mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,size:12pt,font:zh-serif,bold:false,a:left,sticky:false,space:6pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,18pt - size),spacing:6pt,justify:a==left and not bold)
      if a==left{c}else{align(a,c)}
    })
  }
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  row(meta.title,size:18pt,font:zh-strong,bold:true,sticky:true)
  if has(p("subtitle")){row([——#p("subtitle")],size:14pt,font:zh-strong,bold:true,sticky:true)}
  row(names(),font:zh-kai,sticky:units.len()>0)
  let u=addr()
  if u.len()>0{row(u.join("；"),size:10.5pt,sticky:true)}
  if not meta.is_blind and (has(p("funding")) or has(p("correspondence")) or mails.len()>0){
    footnote(numbering:_=>[],{
      if has(p("funding")){[基金项目：#p("funding")];parbreak()}
      if has(p("correspondence")) or mails.len()>0{[通信作者：#p("correspondence")#if mails.len()>0{[ E-mail: #mails.join("; ")]}]}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){row([#strong[摘要]#h(1em)#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词]#h(1em)#meta.keywords_list.join("　")],size:10.5pt)}
  row(p("title_en"),size:15pt,font:latin-sans,bold:true,sticky:true)
  if has(p("subtitle_en")){row([— #p("subtitle_en")],size:12pt,font:latin-sans,bold:true,sticky:true)}
  row(names(trans:true),font:latin-serif,size:11pt,sticky:true)
  let eu=addr(trans:true)
  if eu.len()>0{row(eu.join("; "),size:10.5pt,font:latin-serif,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract]#h(1em)#s("abstract-en")],font:latin-serif,size:10.5pt,sticky:meta.keywords_en_list.len()>0)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords]#h(1em)#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set align(left)
  show heading:it=>{
    let intro=it.level==1 and it.body in ([引言],[前言])
    if intro{counter(heading).update(0)}
    block(width:100%,above:6pt,below:6pt,sticky:true,[
      #if intro{[0];h(1em)}else if it.numbering!=none{counter(heading).display(it.numbering);h(1em)}
      #it.body
    ])
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(size:10.5pt,font:zh-serif)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  if has(s("bibliography")) or has(s("bib_manual")){
    row([参考文献],font:zh-strong,bold:true,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)
  }
  if has(s("appendix")){render-appendix(s("appendix"))}
  if not meta.is_blind{
    if has(p("author_bio")){row([#strong[作者简介]#h(1em)#p("author_bio")],size:10.5pt)}
    if has(p("author_contribution")){row([#strong[作者贡献：]#p("author_contribution")],size:10.5pt)}
    if has(p("contact")){row([#strong[联系方式：]#p("contact")],size:10.5pt)}
  }
}
