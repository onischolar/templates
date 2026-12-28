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
  let one=g("paper_length",d:"full")=="one"
  let face=("Times New Roman",)+latin-serif
  let kface=zh-serif
  let nums(a)=units(a).map(u=>"*"*(orgs.position(x=>x.name==u.name)+1)).join(",")
  let names(english:false)= {
    let aa=if english {en-authors}else{authors}
    aa.map(a=>{
      let k=authors.position(z=>z.name==a.name)
      [#if english {eauthor(a)}else{a.name}#if has(nums(a)){super(nums(a))}#if k+1==presenter {super("†")}]
    }).join(if english {[, ]}else{[ · ]})
  }
  let affiliation(english:false)=orgs.filter(u=>not english or has(u.at("name_en",default:""))).map(u=>[#("*"*(orgs.position(x=>x.name==u.name)+1))#if english{u.name_en}else{u.name}]).join(", ")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:15mm,left:20mm,right:20mm),columns:2,numbering:none)
  set columns(gutter:7.5mm)
  set text(font:kface,size:10pt,lang:"ko",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:8.5pt,all:true),justify:true,leading:3pt,spacing:3pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-strong,weight:"bold",size:11pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:6pt,below:4pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4):set text(size:10pt)
  show figure.caption:set text(font:face,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure(gap:4pt)
  set figure.caption(separator:[ ])
  show figure:set block(above:5pt,below:5pt)
  show table:set text(size:9pt)
  set table(inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  place(top,scope:"parent",float:true,{
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(center,{
      text(font:zh-strong,size:15pt,weight:"bold",meta.title)
      if authors.len()>0 {v(6pt);text(size:12pt,names())}
      if orgs.len()>0 {block(affiliation())}
      if has(g("title_en")) {v(8pt);text(font:face,size:14pt,weight:"bold",g("title_en"))}
      if en-authors.len()>0 {v(5pt);text(font:face,size:12pt,names(english:true))}
      if has(affiliation(english:true)) {block(text(font:face,affiliation(english:true)))}
    })
    if not one {
      if meta.keywords_list.len()>0 {v(5pt);text(font:face,[Key Words: #meta.keywords_list.join(", ")]);parbreak()}
      let ab=if has(s("abstract-en")) {if has(s("abstract")) and s("abstract")!=s("abstract-en"){s("abstract");parbreak();s("abstract-en")}else{s("abstract-en")}}else{s("abstract")}
      if has(ab) {v(4pt);align(center,strong([Abstract]));set text(font:face,size:10pt);ab}
    }
    v(6pt)
  })
  if named and authors.len()>0 {
    let email=authors.at(presenter - 1,default:(:)).at("email",default:"")
    if has(email) {
      footnote(numbering:n=>[],text(font:face,size:8pt,[† Presenting Author, #email]))
      counter(footnote).update(0)
    }
  }
  if one{
    let omitted=()
    if has(s("abstract")) or has(s("abstract-en")){omitted.push(if meta.lang.starts-with("en"){"Abstract"}else{"초록"})}
    if meta.keywords_list.len()>0{omitted.push(if meta.lang.starts-with("en"){"Keywords"}else{"핵심어"})}
    if omitted.len()>0{block(width:100%,above:6pt,text(style:"italic",if meta.lang.starts-with("en"){[#omitted.join(", ") not included in the one-page paper. Select 2–6-page paper to inspect the material.]}else{[1쪽 논문에 포함되지 않는 항목: #omitted.join(", "). 2–6쪽 논문을 선택하여 확인하십시오.]}))}
  }
  slots.body
  if named and has(s("acknowledgements")){heading(numbering:none)[후 기];s("acknowledgements")}
  if has(s("bib_manual")) or has(s("bibliography")) {
    heading(numbering:none)[참고문헌]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:9pt,leading:3pt,entry-spacing:3pt)}
    else if has(s("bib_manual")) {render-bib(s("bib_manual"),size:9pt,leading:3pt,entry-spacing:3pt)}
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[부록])
    s("appendix")
  }
}
