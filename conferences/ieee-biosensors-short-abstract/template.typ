#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=authors.map(units).flatten().dedup(key:u=>u.name)
  let face=("Times New Roman",)+latin-serif
  set document(title:meta.title,author:authors.map(a=>a.name))

  let idx(z)=str(orgs.position(x=>x.name==z)+1)
  let pi=g("presenter-index",d:"1")
  let ci=g("corresponding-index",d:"1")
  let index(z)=if z.match(regex("^[1-9][0-9]*$"))!=none{int(z)-1}else{0}
  let presenter=index(pi)
  let correspondent=authors.at(index(ci),default:none)
  let edition=g("conference-edition")
  let details=g("conference-details")
  set page(paper:"a4",margin:(x:20mm,top:25mm,bottom:20mm),numbering:none,header-ascent:40%,header:{
    set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
    align(right,block({
      text(size:10pt,weight:"bold",[#text("Option C: Short Abstract - IEEE BioSensors")#if has(edition){[ #edition]}])
      if has(details){linebreak();text(size:9pt,details)}
    }))
  })
  set text(font:face,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.15in,all:true),leading:1.5pt,spacing:1.5pt,justify:true)
  block(width:100%,below:8pt,align(center,text(size:18pt,meta.title)))
  if authors.len()>0{
    let by=authors.enumerate().map(((i,a))=>{
      let ids=units(a).map(u=>idx(u.name)).dedup().join(",")
      [#if i==presenter{underline(a.name)}else{a.name}#if has(ids){super(ids)}]
    }).join([, ])
    block(width:100%,below:2pt,align(center,text(size:10pt,by)))
    if orgs.len()>0{
      block(width:100%,below:9pt,align(center,text(size:10pt,weight:"bold",orgs.map(u=>[#super(idx(u.name))#u.name]).join([; ]))))
    }
    if correspondent!=none{
      let mail=correspondent.at("email",default:"")
      block(width:100%,below:12pt,{
        set par(first-line-indent:0pt,justify:false)
        [Corresponding Author: #correspondent.name#if has(mail){[ (#mail)]}]
      })
    }
  }
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:3pt)
  set figure(gap:4pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt)
  show figure:set block(above:7pt,below:7pt)
  if has(s("abstract")){s("abstract");parbreak()}
  if has(s("body")){s("body")}
  if not meta.is_blind and has(s("acknowledgements")){block(above:6pt,s("acknowledgements"))}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1")
    s("appendix")
  }
  if has(s("figures")) or has(s("tables")) or has(s("bibliography")){
    pagebreak(weak:true)
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
    if has(s("bibliography")){
      block(sticky:true,above:8pt,below:4pt,text(size:9pt,[REFERENCES]))
      render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt,hanging-indent:12pt)
    }
  }
}

