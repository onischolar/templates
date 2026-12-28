#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let authors=if meta.is_blind{()}else{meta.authors}
  let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units=authors.map(membership).flatten().dedup()
  let primary=authors.find(a=>a.name==get("corresponding_author"))
  if primary==none{primary=authors.find(a=>a.at("email",default:"")!="")}
  let names=authors.map(a=>{
    let i=membership(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
    [#a.name#if i!=""{super(i)}]
  })
  let blue=rgb("#0c7daf")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:12pt,spacing:12pt,justify:true)
  let title()=block(width:100%,sticky:true,below:12pt,{
    set par(first-line-indent:0pt,leading:14pt,spacing:14pt,justify:false)
    text(meta.title,size:14pt,weight:"bold",fill:blue)
  })
  let note(name,body)=block(width:100%,above:8pt,[#text(name,fill:blue,weight:"bold") #body])
  if not meta.is_blind{
    title()
    if names.len()>0{
      let byline=if names.len()==1{names.first()}else{names.slice(0,-1).join([, ])+[ and ]+names.last()}
      block(width:100%,above:6pt,byline)
    }
    if units.len()>0{
      block(width:100%,above:6pt,units.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join([; ]))
    }
    if primary!=none{
      let email=primary.at("email",default:"")
      let orcid=get("corresponding_orcid")
      block(width:100%,above:6pt,[
        *Corresponding author:* #primary.name
        #if email!=""{[; Email: #link("mailto:"+email,email)]}
        #if get("corresponding_contact")!=""{[; #get("corresponding_contact")]}
        #if orcid!=""{[; ORCID: #link("https://orcid.org/"+orcid,orcid)]}
      ])
    }
    if "acknowledgements" in slots{note([Acknowledgements.],slots.acknowledgements)}
    if get("data_availability")!=""{note([Data availability statement.],get("data_availability"))}
    if get("funding")!=""{note([Funding statement.],get("funding"))}
    if get("disclosures")!=""{note([Competing interests.],get("disclosures"))}
    else if get("conflict_status")=="none"{note([Competing interests.],[The author(s) declare none.])}
    if get("other_identifying_information")!=""{block(width:100%,above:8pt,get("other_identifying_information"))}
  }
  if meta.is_blind and meta.at("cover_only",default:false){title()}
  if not meta.at("cover_only",default:false){
    if not meta.is_blind{pagebreak()}
    set par(leading:15.6pt,spacing:15.6pt)
    title()
    if "abstract" in slots{
      block(width:100%,sticky:true,[*Abstract*])
      slots.abstract
      let ks=meta.at("keywords_list",default:())
      if ks.len()>0{block(width:100%,[*Keywords:* #ks.slice(0,calc.min(5,ks.len())).join(", ")])}
    }
    set heading(numbering:"1.1")
    show heading:set block(above:43.2pt,below:15.6pt,sticky:true)
    show heading:set text(size:12pt,weight:"bold",fill:blue)
    show heading.where(level:2):set text(weight:"regular",style:"italic")
    show heading.where(level:3):set text(weight:"regular",style:"italic")
    show heading.where(level:4):set text(size:12pt,weight:"bold",style:"italic",fill:blue)
    set figure(gap:6pt)
    set figure.caption(separator:[. ])
    show figure.where(kind:image):set figure(supplement:[Figure])
    show figure.where(kind:table):set figure(supplement:[Table])
    show figure.where(kind:table):set figure.caption(position:top)
    show figure:set block(above:8pt,below:8pt)
    show figure.caption:set text(size:12pt,weight:"bold")
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    show figure.caption.where(position:top):set block(sticky:true)
    show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set table(stroke:(_,y)=>(top:if y==0 {.8pt},bottom:if y==0 {.6pt}),inset:4pt)
    let ruled-table(t)={
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(k=>k.func()==table.hline){
        table(columns:t.columns,stroke:none,table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.6pt)),..t.children.slice(1),table.hline(stroke:.8pt))
      }else{t}
    }
    show table:t=>{
      if t.children.any(x=>x.func()==table.hline or x.func()==table.vline or x.func()==table.footer or (x.func()==table.header and x.children.any(y=>y.func()==table.hline or y.func()==table.vline))) {t}else{align(center,block(breakable:true,stroke:(bottom:.8pt),t))}
    }
    show figure.where(kind:table): f => {
      let parts=oni-parts(f)
      if parts==none or parts.body.func()!=table {return f}
      let whole=block({
        set par(first-line-indent:0pt,hanging-indent:0pt)
        if parts.above and parts.caption!=none {parts.captions;v(figure.gap,weak:true)}
        align(center,ruled-table(parts.body))
        if not parts.above and parts.caption!=none {v(figure.gap,weak:true);parts.captions}
        if parts.note!=none {block(above:.35em,align(left,text(size:.85em,parts.note)))}
        parts.footnotes
      })
      if f.placement==none {whole}else{place(f.placement,scope:f.scope,float:true,whole)}
    }
    show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    set math.equation(numbering:"(1)",number-align:right)
    {
      set par(first-line-indent:(amount:36pt,all:false))
      slots.body
    }
    if slots.bibliography!=none and slots.bibliography!=[]{
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
    }
    if "appendix" in slots{
      heading(numbering:none)[Appendix]
      slots.appendix
    }
  }
}
