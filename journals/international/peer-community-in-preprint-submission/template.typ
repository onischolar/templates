#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let memberships(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units=authors.map(memberships).flatten().dedup()
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let same=get("equal_contributors").split(", ")
  let names=authors.map(a=>{
    let i=memberships(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
    let id=i
    let hash=if a.name in same{"#"}else{""}
    [#a.name#if id+hash!=""{super(hash+if id!="" and hash!=""{","+id}else{id})}]
  })
  let blue=rgb("#346e92")
  let running=if meta.is_blind{""}else{get("running_authors")}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:72pt,top:72pt,bottom:70pt),header-ascent:12pt,footer-descent:13pt,numbering:none,
    header:context{
      let p=counter(page).get().first()
      if p>1{
        place(left+bottom,dx:-28.35pt,block(width:507.97pt,{
          set text(font:latin-sans,size:11pt,fill:blue)
          let pair=if calc.even(p){(str(p),running)}else{(running,str(p))}
          grid(columns:(1fr,1fr),align:(left,right),..pair)
          v(2pt)
          line(length:100%,stroke:.5pt+blue)
        }))
      }
    },
    footer:context{
      let p=counter(page).get().first()
      if p>1{
        place(left+top,dx:-28.35pt,block(width:507.97pt,{
          line(length:100%,stroke:.5pt+blue)
          v(2pt)
          align(center,text(font:latin-sans,size:11pt,str(p)))
        }))
      }
    })
  set text(font:latin-sans,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:16.4pt,leading:4.7pt,spacing:4.7pt,justify:true)
  let front(body,s,l,before,bold:false)=block(width:100%,above:before,{
    set par(first-line-indent:0pt,leading:l,spacing:l,justify:false)
    text(body,size:s,weight:if bold{"bold"}else{"regular"})
  })
  block(width:90%,{
    front(meta.title,25pt,4.8pt,0pt,bold:true)
    if names.len()>0{
      let byline=if names.len()==1{names.first()}else{names.slice(0,-1).join([, ])+[ and ]+names.last()}
      front(byline,17.2pt,3.5pt,14pt)
    }
    if not meta.is_blind and get("preprint_doi")!=""{front(text(fill:blue,link(get("preprint_doi"),get("preprint_doi"))),12pt,2.5pt,9pt)}
    if "abstract" in slots{
      front([Abstract],20.7pt,3pt,21pt,bold:true)
      block(width:100%,{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
        slots.abstract
      })
    }
    let keys=meta.at("keywords_list",default:())
    if keys.len()>0{front([*Keywords:* #keys.join(", ")],10pt,2pt,10pt)}
    if units.len()>0{
      let ul=units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join([, ])
      front([#ul#if authors.any(a=>a.name in same){[, #super("#")Equal contribution]}],8pt,2pt,10pt)
    }
    if primary!=none and primary.at("email",default:"")!=""{
      front([Correspondence],10pt,2pt,10pt,bold:true)
      front(text(fill:blue,link("mailto:"+primary.email,primary.email)),10pt,2pt,2pt)
    }
  })
  pagebreak()
  set par.line(numbering:n=>text(font:latin-sans,size:7pt,str(n+1)),number-margin:left,number-clearance:10pt,number-align:right,numbering-scope:"document")
  set heading(numbering:none)
  show heading:set block(above:15pt,below:8pt,sticky:true)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1):it=>block(width:100%,sticky:true,align(center,text(it.body,size:12pt,weight:"bold")))
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(style:"italic",size:10pt,weight:"bold")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure:set par.line(numbering:none)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table:set par.line(numbering:none)
  set table(stroke:.35pt,inset:3pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set par.line(numbering:none)
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  if "appendix" in slots{heading[Appendix];slots.appendix}
  if not meta.is_blind{
    if "acknowledgements" in slots{heading[Acknowledgements];slots.acknowledgements}
    if get("funding")!=""{heading[Fundings];get("funding");parbreak()}
  }
  let decl=if meta.is_blind{get("anonymous_disclosures")}else{get("disclosures")}
  if decl!=""{heading[Conflict of interest disclosure];decl;parbreak()}
  let access=(get(if meta.is_blind{"anonymous_data_availability"}else{"data_availability"}),
    get(if meta.is_blind{"anonymous_software_availability"}else{"software_availability"}),get("supplemental_availability")).filter(s=>s!="")
  if access.len()>0{
    heading[Data, script, code, and supplementary information availability]
    for data in access{block(width:100%,data)}
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading[References]
    render-bib(slots.bibliography,size:11pt,leading:4.7pt,entry-spacing:4.7pt,hanging-indent:16.4pt)
  }
}
