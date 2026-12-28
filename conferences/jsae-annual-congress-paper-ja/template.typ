#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,[],[ ],"",())
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let ord(a)=units(a).map(u=>str(orgs.position(o=>o.name==u.name)+1))
  let en-authors=authors.filter(a=>has(a.at("name_en",default:"")))
  let eauthor(a)=a.at("name_en",default:"")
  let presenter=g("presenter_index",d:1)
  let local = true
  let face = ("MS Mincho",) + latin-text + cjk-faces.ja.serif
  let ab = if local and has(s("abstract-en")) {
    if has(s("abstract")) and s("abstract") != s("abstract-en") {s("abstract");parbreak();s("abstract-en")} else {s("abstract-en")}
  } else {s("abstract")}
  let names(english:false)= {
    let a=if english and local {en-authors} else {authors}
    a.map(x=>{
      let j=authors.position(z=>z.name==x.name)
      let who=if english and local {eauthor(x)} else {x.name}
      let ns=ord(x)
      [#if j+1==presenter {underline(who)} else {who}#if ns.len()>0 {super(ns.join(",")+")")}]
    }).join([　])
  }
  let affiliation(english:false)=orgs.enumerate().map(((j,u))=>{
    let n=if english and has(u.at("name_en",default:"")) {u.name_en}else{u.name}
    let emails=authors.filter(a=>units(a).any(x=>x.name==u.name)).map(a=>a.at("email",default:"")).filter(has).dedup()
    [#(j+1)) #n#if emails.len()>0 {[ (E-mail: #emails.join(", "))]}]
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,left:18mm,right:18mm),columns:2,numbering:none)
  set columns(gutter:if local{8mm}else{5mm})
  set text(font:face,size:9pt,lang:if local{"ja"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),justify:true,leading:5.5pt,spacing:5.5pt)
  set heading(numbering:"1.1")
  show heading:set text(font:if local{("MS Gothic",)+latin-text+cjk-faces.ja.sans}else{face},size:9pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:6pt,below:4pt,sticky:true)
  set figure(gap:4pt)
  set figure.caption(separator:[ ])
  show figure: set block(above:5pt,below:5pt)
  show figure.caption:set text(font:("Times New Roman",)+latin-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show table:set text(size:8pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    align(center,{
      text(size:if local{14pt}else{16pt},meta.title)
      if has(g("subtitle")){block(above:3pt,below:3pt,text(size:if local{9pt}else{11pt},[- #g("subtitle") -]))}
      if authors.len()>0{v(9pt);text(size:if local{9pt}else{11pt},weight:if local{"regular"}else{"bold"},names())}
      if local {
        if has(g("title_en")){v(9pt);text(font:("Times New Roman",)+latin-serif,size:11pt,g("title_en"))}
        if has(g("subtitle_en")){block(text(font:latin-serif,size:9pt,[- #g("subtitle_en") -]))}
        if en-authors.len()>0{v(6pt);text(font:latin-serif,size:9pt,names(english:true))}
      }else{
        for a in affiliation(english:true){block(text(font:face,size:9pt,style:"italic",a))}
      }
    })
    if has(ab){v(8pt);set text(font:("Times New Roman",)+latin-serif,size:9pt);if not local{strong([ABSTRACT: ])};ab;parbreak()}
    let key=if local{if meta.keywords_en_list.len()>0{meta.keywords_en_list}else{meta.keywords_list}}else{meta.keywords_list}
    if key.len()>0 or has(g("free_keywords")) or has(g("category_code")){
      v(5pt)
      set text(font:("Times New Roman",)+latin-serif,size:9pt)
      if not local and key.len()>0{[Standardized: ]}
      strong(key.join(if local{"、"}else{", "}))
      if has(g("free_keywords")){if key.len()>0{[; ]};if not local{[Free: ]};g("free_keywords")}
      if has(g("category_code")){[ (#g("category_code"))]}
    }
    v(7pt)
  })
  if orgs.len()>0 {
    // Native footnote reserves a measured region in the first column and can continue on later pages.
    footnote(numbering:n=>[],{
      set text(font:face,size:9pt)
      set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
      for a in affiliation() {a;parbreak()}
    })
    counter(footnote).update(0)
  }
  slots.body
  if named and has(s("acknowledgements")) {heading(numbering:none)[謝辞];s("acknowledgements")}
  if has(s("bib_manual")) or has(s("bibliography")) {
    heading(numbering:none)[参考文献]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")) {render-bib(s("bib_manual"),size:9pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[付録])
    s("appendix")
  }
}
