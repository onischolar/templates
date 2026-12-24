#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let p(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in ("",none,[],[ ])
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let identity=named and p("document_part")=="title-page"
 let B(c,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,c)
 let H(c,above:0pt)=B(strong(c),above:above,below:8pt,sticky:true)
 let folio=context align(center,text(font:latin-sans,size:11pt,top-edge:11pt,bottom-edge:0pt,str(counter(page).get().first())))
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"us-letter",margin:72pt,header-ascent:26.5pt,footer-descent:8.8pt,
  header:align(left,text(font:latin-sans,size:10pt,style:"italic",weight:if identity{"regular"}else{"bold"},top-edge:10pt,bottom-edge:0pt,[Journal of Chinese Architecture and Urbanism])),
  footer:if identity {none}else{folio})
 set text(font:zh-serif,size:12pt,lang:"en",region:"US",top-edge:13pt,bottom-edge:0pt)
 set par(leading:7.7pt,spacing:15.7pt,justify:true,first-line-indent:0pt)
 B(emph[Original Article],below:if identity {15.7pt}else{19.8pt},sticky:true)
 B(strong(meta.title),below:15.7pt,sticky:true)
 let author-block()={
  let u(a)=a.at("affiliation_list",default:()).filter(v=>ok(v.name))
  let all=authors.map(u).flatten()
  let names=all.map(a=>a.name).dedup()
  let addr(n)={
   let v=all.find(a=>a.name==n and ok(a.at("name_en",default:"")))
   if v==none {n}else{v.name_en}
  }
  let equal=p("equal_authors").split(regex(";\\s*"))
  let matched(a)=ok(a.name) and a.name in equal
  let corr(a)=a.at("corresponding",default:false)
  if authors.len()>0 {B(authors.map(a=>{
   let n=u(a).map(v=>v.name).dedup().map(x=>str(1+names.position(v=>v==x)))
   [#a.name#if n.len()>0 or matched(a) or corr(a){super(n.join(",")+if matched(a){"†"}else{""}+if corr(a){"*"}else{""})}]
  }).join(", "),below:15.7pt,sticky:true)}
  for n in names {B([#super(str(1+names.position(v=>v==n))) #addr(n)],below:15.7pt)}
  if authors.any(matched){B([#super[†] #emph[These authors contributed equally to this work.]],above:20.7pt,below:15.7pt)}
  for a in authors.filter(a=>corr(a) or ok(a.at("email",default:"")) or ok(a.at("orcid",default:""))) {
   let mail=a.at("email",default:"")
   let id=a.at("orcid",default:"")
   B([#if corr(a){[\*Corresponding author: ]}#a.name#if ok(mail){[ (#link("mailto:"+mail,mail))]}#if ok(id){[; ORCID: #link(if id.starts-with("https://orcid.org/"){id}else{"https://orcid.org/"+id},id)]}],below:15.7pt)
  }
 }
 if identity {author-block()}
 if not identity and ok(p("running_title")) {
  B([#emph[Running title:] #(p("running_title"))],below:2pt,sticky:true)
  B(line(length:100%,stroke:0.75pt),below:15.7pt,sticky:true)
 }
 let back-matter()={
  let rows=(("acknowledgements",[Acknowledgments]),
    ("funding_statement",[Funding]),
    ("conflict_statement",[Conflict of interest]),
    ("contribution_statement",[Author contributions]),
    ("ethics_statement",[Ethics approval and consent to participate]),
    ("consent_statement",[Consent for publication]),
    ("data_statement",[Availability of data]),
    ("further_disclosure",[Further disclosure]))
  let content(k)=if k=="acknowledgements"{s(k)}else{p(k)}
  if rows.any(x=>ok(content(x.first()))) {
   pagebreak(weak:true)
   H([Back matter:])
   for (k,l) in rows {if ok(content(k)){H(l,above:20.7pt);B(content(k),below:8pt)}}
  }
 }
 let kw=meta.at("keywords_list",default:())
 if identity {
  {
   set par(leading:0.8pt,spacing:0.8pt)
   if ok(s("abstract")){H([Abstract]);B(s("abstract"),below:12pt)}
   if kw.len()>0{H([Keywords]);B(kw.join("; "),below:0pt)}
  }
  back-matter()
 }else{
  if named {author-block()}
  if ok(s("abstract")){B(strong[Abstract],below:15.5pt,sticky:true);B(s("abstract"),below:15.7pt)}
  if kw.len()>0 {
   B([#strong[Keywords:] #kw.join("; ")],below:2pt,sticky:true)
   B(line(length:100%,stroke:0.75pt),below:27.7pt,sticky:true)
  }
  set heading(numbering:"1.1.")
  show heading:it=>context {
   let n=if it.numbering==none or it.depth>3 {[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(.25em)]}
   H(n+it.body,above:13pt)
  }
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:7.7pt,spacing:7.7pt,justify:false)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(stroke:.5pt,inset:(x:4pt,y:3pt))
  show table.header:set text(weight:"bold")
  show table.cell:set par(first-line-indent:0pt,leading:7.7pt,spacing:7.7pt,justify:false)
  if ok(s("body")){s("body")}
  let bib=slots.at("bib_entries",default:())
  if slots.bibliography not in (none,[],[ ]) {H([References],above:20.7pt)
   (slots.at("bib_manual", default: none))
   oni-bib-default(entries:bib,mode:"plain",leading:2.87pt,entry-spacing:15.87pt)
  }
  if ok(s("appendix")){H([Appendix],above:20.7pt);s("appendix")}
  if named {back-matter()}
 }
}
