#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:[])
  let has(x) = x not in (none, "", [], [ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let venue=g("venue",d:"standard")
  let pipelines=venue=="pipelines"
  let cictp=venue=="cictp"
  let info(a)={
    let values=(a.at("role",default:""),a.at("department",default:""),..affiliations(a),a.at("location",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("note",default:"")).filter(x=>has(x)).dedup()
    if values.len()==0{""}else{values.join(", ")}
  }
  let affiliated=authors.enumerate().filter(((i,a))=>has(info(a)) or has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or a.at("corresponding",default:false))
  let names = authors.map(a=>a.name)
  let contact(a) = a.at("email",default:"")
  set document(title:meta.title,author:names)
  let sec(name,content) = {
    if has(content) {
      heading(level:1,numbering:none,name)
      content
    }
  }
  let bib(size:10pt,leading:2pt,hang:1.5em) = {
    if has(s("bibliography")){
      heading(level:1,numbering:none)[References]
      render-bib(s("bibliography"),size:size,leading:leading,entry-spacing:leading,hanging-indent:hang)
    }
  }
  let compact(content) = {
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    content
  }

  set page(paper:"us-letter",margin:1in,header:none,numbering:"1",number-align:bottom+center)

  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:if pipelines{36pt}else if cictp{0pt}else{18pt},all:true),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:10pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:2pt,y:3pt))
  set table(stroke:.5pt) if pipelines or cictp
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  show heading.where(level:1):it=>block(width:100%,sticky:true,above:12pt,below:8pt,strong({if it.numbering!=none{[APPENDIX #context counter(heading).display(it.numbering). ]};upper(it.body)}))
  show heading.where(level:2):it=>strong[#it.body. ]
  show heading.where(level:3):it=>emph[#it.body. ]
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"regular",style:"italic")

  if cictp{v(32pt)}
  if has(meta.title){block(width:100%,above:0pt,below:12pt,align(center,strong(compact(meta.title))))}
  if authors.len()>0{
    let byline=authors.enumerate().map(((i,a))=>{
      let n=affiliated.position(x=>x.first()==i)
      [#a.name#if n!=none{super(str(n+1))}]
    })
    block(width:100%,below:8pt,align(center,compact(byline.join("; ",last:"; and "))))
    for (j,entry) in affiliated.enumerate(){
      let a=entry.last()
      let addr=info(a)
      let email=contact(a)
      let oid=a.at("orcid",default:"")
      let cor=a.name==g("corresponding_author") or a.at("corresponding",default:false)
      block(width:100%,compact([#super(str(j+1))#addr#if cor{if has(addr){[ ]};[(corresponding author)]}#if has(oid){if has(addr) or cor{[. ]};[ORCID: #link(if oid.starts-with("http"){oid}else{"https://orcid.org/"+oid},oid)]}#if has(email){if has(addr) or cor or has(oid){[. ]};[Email: #link("mailto:"+email,email)]}]))
    }
  }
  sec([Abstract],s("abstract"))
  oni-run-in-headings(slots.body,levels:(2,3))
  let anon-ack=s("anonymous-acknowledgements")
  if (not meta.is_blind and has(s("acknowledgements"))) or has(anon-ack){
    sec([Acknowledgments],{if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")};if has(anon-ack){anon-ack}})
  }
  if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1")
    show heading.where(level:1):set heading(supplement:[Appendix])
    s("appendix")
  }
  bib(size:12pt,leading:2pt,hang:18pt)
}
