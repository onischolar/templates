#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let author-units(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup()
  let units=authors.map(author-units).flatten().dedup()
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let names=authors.map(a=>{
    let ns=author-units(a).map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if ns.len()>0{super(ns.join(","))}]
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  let tag=if meta.is_blind{""}else{get("footer_surname")}
  let date=get("submission_date")
  let record=(tag,date).filter(x=>x!="").join(", ")
  set page(paper:"us-letter",margin:1in,header:none,footer-descent:19pt,numbering:none,
    footer:context {
      set text(font:latin-serif,size:12pt)
      grid(columns:(1fr,auto,1fr),[],str(counter(page).get().first()),align(right,record))
    })
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:17.6pt,leading:11.9pt,spacing:11.9pt,justify:true)
  set par.line(numbering:n=>text(font:latin-sans,size:6pt,str(n)),number-margin:left,number-clearance:21.6pt,number-align:right,numbering-scope:"document")
  let front(b,size,lead,space,bold:false)=block(width:100%,above:space,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(center,text(b,size:size,weight:if bold{"bold"}else{"regular"}))
  })
  v(28pt)
  front(meta.title,14.4pt,15.2pt,0pt,bold:true)
  if names.len()>0{
    let byline=if names.len()==1{names.first()}else{names.slice(0,-1).join([, ])+[ and ]+names.last()}
    front(byline,12pt,11.9pt,25pt)
    if units.len()>0{
      let lines=units.enumerate().map(((i,u))=>{
        let addr=authors.filter(a=>u in author-units(a) and a.at("email",default:"")!="")
        [#super(str(i+1))#u#if addr.len()>0{[. Email: #addr.map(a=>link("mailto:"+a.email,a.email)).join([; ])]}]
      })
      front(lines.join(linebreak()),12pt,11.9pt,13pt)
    }
    if primary!=none and author-units(primary).len()==0 and primary.at("email",default:"")!=""{
      front([Email: #link("mailto:"+primary.email,primary.email)],12pt,11.9pt,6pt)
    }
  }
  set heading(numbering:none)
  show heading:set block(above:13pt,below:9pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):e=>block(width:100%,sticky:true,text(upper(e.body),font:latin-sans,size:12pt,weight:"bold"))
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  if "abstract" in slots{v(25pt);heading[Abstract];slots.abstract}
  if get("practical_applications")!=""{heading[Practical Applications];get("practical_applications");parbreak()}
  set figure(gap:7pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:8pt,below:8pt)
  show figure:set par.line(numbering:none)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set par.line(numbering:none)
  set table(stroke:none,inset:4pt)
  show table:t=>{
    let hs=t.children.at(0,default:none)
    if hs!=none and hs.func()==table.header and not t.children.any(k=>k.func()==table.hline){
      table(columns:t.columns,table.header(table.hline(stroke:.8pt),..hs.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)",number-align:right)
  slots.body
  if "appendix" in slots{
    counter(heading).update(0)
    set heading(numbering:"I")
    show heading.where(level:1):h=>{
      let no=context{
        let n=counter(heading).get().first()
        let all=query(heading.where(level:1)).filter(x=>x.numbering=="I")
        if all.len()>1{[ #numbering("I",n)]}else{[]}
      }
      block(width:100%,sticky:true,[
        #text([APPENDIX#no],font:latin-sans,weight:"bold")
        #linebreak()
        #h.body
      ])
    }
    slots.appendix
  }
  let data=if meta.is_blind{get("anonymous_data_availability")}else{get("data_availability")}
  if data!=""{heading[Data Availability Statement];data;parbreak()}
  if not meta.is_blind and ("acknowledgements" in slots or get("funding")!=""){
    heading[Acknowledgments]
    if "acknowledgements" in slots{slots.acknowledgements}
    if get("funding")!=""{parbreak();get("funding")}
  }
  let disclaimer=if meta.is_blind{get("anonymous_disclaimer")}else{get("disclaimer")}
  if disclaimer!=""{heading[Disclaimer];disclaimer;parbreak()}
  if get("notation")!=""{heading[Notation];[The following symbols are used in this paper:];parbreak();get("notation");parbreak()}
  if get("supplemental_materials")!=""{heading[Supplemental Materials];get("supplemental_materials");parbreak()}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading[References]
    render-bib(slots.bibliography,size:12pt,leading:11.9pt,entry-spacing:11.9pt)
  }
}
