#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let journal=get("journal_name")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:90pt,y:72pt),header-ascent:21pt,footer-descent:22pt,numbering:none,
    header:if journal!=""{align(center,text(journal,font:("Calibri",)+latin-sans,size:12pt))}else{none},
    footer:context align(center,text(font:("Calibri",)+latin-sans,size:12pt,str(counter(page).get().first()))))
  set text(font:("Calibri",)+latin-sans,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:36pt,leading:14.5pt,spacing:14.5pt,justify:false)
  set par.line(numbering:n=>text(font:latin-serif,size:7pt,str(n)),number-align:right,
    number-margin:left,number-clearance:9pt,numbering-scope:"document")
  block(width:100%,below:20pt,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    align(center,text(meta.title,size:24pt))
  })
  for a in authors{
    block(width:100%,above:6pt,below:6pt,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      let same=primary!=none and a.name==primary.name
      [#a.name#if same{super("*")}]
      let aff=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x=>x!="").dedup().join("; ")
      if aff not in ("",none){linebreak();aff}
      let addr=a.at("address",default:"")
      if addr!=""{linebreak();addr}
      let email=a.at("email",default:"")
      if email!=""{linebreak();link("mailto:"+email,email)}
      let member=a.at("membership",default:"")
      if member!=""{linebreak();member}
    })
  }
  if primary!=none{
    block(width:100%,above:8pt,below:12pt,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      text([#text("*") #primary.name, Corresponding author],size:10pt)
    })
  }
  set heading(numbering:none)
  show heading:set block(above:12pt,below:12pt,sticky:true)
  show heading:set text(font:("Calibri",)+latin-sans,size:12pt,weight:"regular")
  show heading.where(level:1):e=>block(width:100%,sticky:true,upper(e.body))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  if "abstract" in slots{
    heading[Abstract]
    block(width:100%,{set text(size:10pt);set par(first-line-indent:0pt,leading:12.8pt,spacing:12.8pt);slots.abstract})
  }
  set figure(gap:7pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure:set par.line(numbering:none)
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set par.line(numbering:none)
  set table(stroke:.35pt,inset:3pt)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  if "appendix" in slots{heading[Appendix];slots.appendix}
  if not meta.is_blind{
    if "acknowledgements" in slots{heading[Acknowledgment];slots.acknowledgements}
    if get("funding")!=""{heading[Funding];get("funding");parbreak()}
  }
  let decl=if meta.is_blind{get("anonymous_disclosures")}else{get("disclosures")}
  if decl!=""{heading[Conflict of Interest];decl;parbreak()}
  let data=if meta.is_blind{get("anonymous_data_availability")}else{get("data_availability")}
  if data!=""{heading[Data Availability];data;parbreak()}
  if get("nomenclature")!=""{heading[Nomenclature];get("nomenclature");parbreak()}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading[References]
    render-bib(slots.bibliography,size:12pt,leading:14.5pt,entry-spacing:14.5pt)
  }
  context{
    for (kind,title,label) in ((image,[Figure Captions List],"Fig."),(table,[Table Caption List],"Table")){
      let items=query(figure.where(kind:kind)).filter(f=>f.caption!=none)
      if items.len()>0{
        block(width:100%,above:18pt,below:12pt,sticky:true,align(center,title))
        for f in items{
          let n=counter(figure.where(kind:kind)).at(f.location()).first()
          block(width:100%,above:5pt,[#link(f.location(),label+" "+str(n)+".") #f.caption.body])
        }
      }
    }
  }
  if get("supplemental")!=""{heading[Supplemental Material];get("supplemental")}
}
