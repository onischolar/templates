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
  show:oni-figures.with(translated:(image:[Figure],table:[Table]),layout:parts=>{
    let captions=block(width:100%,sticky:parts.above,align(left,[#parts.words#parts.captions]))
    if parts.above{captions;parts.body}else{parts.body;captions}
    if parts.note!=none{block(width:100%,above:.35em,align(left,text(size:.85em,parts.note)))}
    parts.footnotes
  })
  let s(k)=slots.at(k,default:none)
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,[],[ ],"",())
  let authors=if meta.is_blind{()}else{meta.authors}
  let all-aff=authors.map(a=>a.affiliation_list).flatten()
  let units=all-aff.map(u=>u.name).filter(has).dedup()
  let idx(u)=str(units.position(v=>v==u)+1)
  let english(u)=all-aff.find(a=>a.name==u and has(a.at("name_en",default:none)))
  let equal-names=p("equal_authors").split(regex("[、，,；;]")).filter(has)
  let equal(a)=equal-names.any(n=>n==a.name or n==" "+a.name or n==a.name+" ")
  let marked=authors.filter(equal)
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or english(u)!=none)).dedup().map(idx)
    if has(n){[#n#if units.len()>1 and ids.len()>0{super(ids.join(","))}#if equal(a){super("†")}#if a.at("corresponding",default:false){super("*")}]}
  }).filter(has).join(", ")
  let addresses(en:false)={
    let known=units.filter(u=>not en or english(u)!=none)
    for u in known{
      if units.len()>1{[#idx(u). ]}
      if en{english(u).name_en}else{u}
      linebreak()
    }
  }
  let mails=authors.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup().join("; ")
  let mail=if has(p("email")){p("email")}else{mails}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:20mm,right:20mm,top:34mm,bottom:37mm),numbering:"1",number-align:center,columns:2)
  set columns(gutter:20pt)
  set text(font:zh-serif,size:10pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:4pt,spacing:4pt,justify:true)
  let row(c,size:10pt,font:zh-serif,bold:false,above:4pt,below:4pt)=if has(c){
    block(width:100%,above:above,below:below,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(3pt,14pt-size),spacing:4pt,justify:false)
      align(left,c)
    })
  }
  let front={
      row([#if has(p("article_type")){strong(p("article_type"))}#if has(p("special_topic")){h(1em);p("special_topic")}],font:zh-strong,size:10pt,below:9pt)
      row(meta.title,size:22pt,font:zh-serif,bold:true,above:12pt,below:16pt)
      if authors.len()>0{
        row(names(),size:14pt,font:zh-kai,below:6pt)
        row(addresses(),size:8pt,above:2pt,below:2pt)
        if marked.len()>0{row([†同等贡献：#marked.map(a=>a.name).join(", ")],size:8pt,above:2pt,below:2pt)}
        if has(mail){row([\*通讯作者, E-mail: #mail],size:8pt,above:2pt,below:2pt)}
        let dates=(if has(p("received")){[收稿日期: #p("received")]},if has(p("accepted")){[接受日期: #p("accepted")]},if has(p("online")){[网络版发表日期: #p("online")]}).filter(has)
        if dates.len()>0{row(dates.join("; "),size:8pt,above:3pt,below:2pt)}
        // In the official submission Word these notices are ordinary text above the abstract,
        // not footnotes. Keep them visible there without creating a footnote in the float.
        row(p("funding"),size:8pt,above:2pt,below:6pt)
      }
      if has(s("abstract")) or meta.keywords_list.len()>0{line(length:100%,stroke:.45pt)}
      if has(s("abstract")){row([#text(font:zh-strong,weight:"bold")[摘要]#h(1em)#s("abstract")],font:zh-fangsong,above:6pt,below:4pt)}
      if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[关键词]#h(1em)#meta.keywords_list.join(", ")],font:zh-fangsong,above:4pt,below:10pt)}
      if has(s("abstract")) or meta.keywords_list.len()>0{line(length:100%,stroke:.45pt)}
  }
  if has(s("body")){
    place(top,scope:"parent",float:true,block(width:100%,front))
  }else{
    set page(columns:1)
    front
  }
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading.where(level:3):set text(font:zh-fangsong,size:10pt,weight:"bold")
  show heading:it=>block(width:100%,sticky:true,above:8pt,below:5pt,[
    #if it.numbering!=none{counter(heading).display(it.numbering);h(.5em)}
    #it.body
  ])
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(width:100%,above:6pt,below:6pt)
  show figure.caption:set align(left)
  show figure.caption:set text(font:zh-serif,size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:3pt,y:2pt))
  show table.cell:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  if has(s("body")){s("body")}
  if has(p("supplements")) or has(s("appendix")){
    heading(numbering:none)[补充材料]
    if has(p("supplements")){row(p("supplements"))}
    if has(s("appendix")){render-appendix(s("appendix"))}
  }
  if (not meta.is_blind and has(s("acknowledgements"))) or has(s("bib_manual")) or has(s("bibliography")) or has(p("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    // Full-width back matter is allowed to paginate rather than trapping it in one float.
    set page(columns:1)
    if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢]#h(1em)#s("acknowledgements")],font:zh-fangsong,size:9.5pt)}
    if has(s("bib_manual")) or has(s("bibliography")){
      block(sticky:true,row(strong[参考文献],size:10pt,font:zh-serif,above:12pt))
      if has(s("bib_manual")) and slots.at("bib_entries",default:()).len()==0{s("bib_manual")}
      else if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:4pt,hanging-indent:1em)}
    }
    row(p("title_en"),size:16pt,font:latin-serif,bold:true,above:12pt,below:10pt)
    if authors.len()>0{
      row(names(en:true),size:12pt,font:latin-serif,below:4pt)
      row(addresses(en:true),size:9pt,font:latin-serif,above:2pt,below:3pt)
      if marked.len()>0{row([†Equal contribution: #marked.map(a=>a.at("name_en",default:a.name)).filter(has).join(", ")],size:9pt,font:latin-serif)}
      if has(mail){row([\*Corresponding author (email: #mail)],size:9pt,font:latin-serif)}
    }
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],font:latin-serif)}
  }
}
