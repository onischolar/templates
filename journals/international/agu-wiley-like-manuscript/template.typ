#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt)
  show footnote.entry: none
  show footnote:n=>[(#n.body)]
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let memberships(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units=authors.map(memberships).flatten().dedup()
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let names=authors.map(a=>{
    let i=memberships(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
    [#a.name#if i!=""{super(i)}]
  })
  set document(title:meta.title,author:authors.map(a=>a.name))
  let journal=get("journal_name")
  let kind=meta.at("article_type",default:"Research Article")
  let blue=rgb("#473c8b")
  set page(paper:"us-letter",margin:(left:173.4pt,right:35.9pt,top:88.8pt,bottom:52pt),
    header-ascent:26pt,footer-descent:17pt,numbering:none,
    background:context{
      let p=counter(page).get().first()
      if p==1{
        place(top+right,dx:-35.9pt,dy:35pt,image("agu-logo-large.svg",height:24pt,alt:"American Geophysical Union"))
        if journal!=""{place(top+left,dx:35.9pt,dy:75pt,text(journal,font:latin-sans,size:22pt,weight:"bold",top-edge:1em,bottom-edge:0pt))}
      }else{
        place(top+left,dx:35.9pt,dy:40pt,image("agu-logo-small.svg",height:24pt,alt:"American Geophysical Union"))
        if journal!=""{
          place(top+left,dx:35.9pt,dy:47pt,block(width:540.2pt,align(center,
            text(journal,font:latin-serif,size:14pt,weight:"bold",fill:blue,top-edge:1em,bottom-edge:0pt))))
        }
        place(top+left,dx:35.9pt,dy:67.9pt,line(length:540.2pt,stroke:1pt+blue))
      }
      place(top+left,dx:35.9pt,dy:747.3pt,line(length:540.2pt,stroke:1pt+blue))
      place(right+top,dx:-11.5pt,dy:261.4pt,rotate(90deg,reflow:true,
        text([This paper has not been peer-reviewed],font:latin-serif,size:14pt,fill:luma(204))))
    },
    footer:context{
      let p=counter(page).get().first()
      let n=counter(page).final().first()
      align(right,text(font:latin-serif,size:9pt,fill:blue,str(p)+" of "+str(n)))
    })
  set text(font:latin-serif,size:9pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.8pt,spacing:8.8pt,justify:true)
  let front(b,size,spacing,bold:false,leading:2pt,fill:black)=block(width:100%,above:spacing,below:0pt,{
    set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
    text(b,size:size,fill:fill,weight:if bold{"bold"}else{"regular"})
  })
  let keys=("key_point_1","key_point_2","key_point_3").map(k=>get(k)).filter(t=>t!="")
  place(top+left,dx:-137.5pt,dy:17pt,block(width:124pt,{
    set text(size:7pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    text(upper(kind),size:11pt,weight:"bold",fill:blue)
    if keys.len()>0{v(22pt);strong(text([Key Points:],fill:blue));set list(indent:3pt,body-indent:4pt,spacing:7pt);list(..keys)}
    if primary!=none{
      v(9pt);strong(text([Correspondence to:],fill:blue));linebreak();primary.name
      if primary.at("email",default:"")!=""{linebreak();link("mailto:"+primary.email,primary.email)}
      let id=get("corresponding_orcid")
      if id!=""{linebreak();link("https://orcid.org/"+id,id)}
    }
  }))
  v(18pt)
  front(meta.title,15pt,0pt,bold:true,leading:3pt,fill:blue)
  if names.len()>0{
    front(names.join([, ]),9pt,10pt,bold:true)
    if units.len()>0{front(units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join(linebreak()),9pt,8pt)}
  }
  let plain=get("plain_language_summary")
  if "abstract" in slots or plain!=""{
    block(width:100%,above:20pt,below:8pt,{
      line(length:100%,stroke:3pt+blue)
      if "abstract" in slots{
        front([#text([Abstract],size:12pt,weight:"bold",fill:blue) #slots.abstract],9pt,4pt,leading:2pt)
      }
      if plain!=""{
        front([#text([Plain Language Summary],size:12pt,weight:"bold",fill:blue) #plain],9pt,6pt,leading:2pt)
      }
      v(4pt)
      line(length:100%,stroke:3pt+blue)
    })
  }
  if meta.keywords_list.len()>0 {front([#strong([Keywords:]) #meta.keywords_list.join(", ")],9pt,6pt,leading:2pt)}
  set heading(numbering:"1.1.")
  show heading:set text(size:9pt,weight:"bold",fill:blue)
  show heading:set block(above:18pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:4):it=>block(width:100%,sticky:true,text(it.body,size:9pt,weight:"bold",fill:blue))
  set figure.caption(separator:[: ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set par.line(numbering:none)
  show figure:set block(above:8pt,below:8pt)
  show table:set par.line(numbering:none)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  // Native cell strokes retain the Wiley-like three-rule table and semantic table tags.
  set table(stroke: (_, y) => if y == 0 { (top: 0.7pt, bottom: 0.5pt) }, inset: 3pt)

  set math.equation(numbering:"(1)",number-align:right)
  {
    set par(leading:3pt,spacing:9pt)
    slots.body
  }
  {
  if "appendix" in slots{
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    set par(leading:3pt,spacing:9pt)
    let appendix-number(n) = numbering("A1", calc.max(1, counter(heading).get().first()), n)
    show figure.where(kind:image):set figure(numbering:appendix-number)
    show figure.where(kind:table):set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let reset-objects() = {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    let nodes = slots.appendix.fields().at("children", default:(slots.appendix,))
    reset-objects()
    for node in nodes {
      if node.func()==heading and node.depth==1 {reset-objects()}
      node
    }
  }
  }
  if not meta.is_blind and ("acknowledgements" in slots or get("funding")!=""){
    heading(numbering:none)[Acknowledgments]
    if "acknowledgements" in slots{slots.acknowledgements}
    if get("funding")!=""{parbreak();get("funding")}
  }
  let open-data=if meta.is_blind{get("anonymous_data_availability")}else{get("data_availability")}
  let open-code=if meta.is_blind{get("anonymous_software_availability")}else{get("software_availability")}
  if open-data!="" or open-code!=""{heading(numbering:none)[Open Research Statement];open-data;if open-data!="" and open-code!=""{parbreak()};open-code}
  let global=if meta.is_blind{get("anonymous_global_research")}else{get("global_research")}
  if global!=""{heading(numbering:none)[Inclusion in Global Research Statement];global}
  let disclosures=if meta.is_blind{get("anonymous_disclosures")}else{get("disclosures")}
  if disclosures!=""{heading(numbering:none)[Conflict of Interest Disclosure];disclosures}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:8pt,leading:2pt,entry-spacing:2pt)
  }

}
