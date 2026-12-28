#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let compact=g("layout",d:"word")=="word"
  let authors=if meta.is_blind{()}else{meta.authors}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let names=authors.map(a=>[#upper(a.name)#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("a)")}]).join([#h(1em)])
  let keywords=(meta.keywords_list+meta.keywords_en_list).dedup()
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:if compact{(x:17mm,top:22mm,bottom:25mm)}else{25mm},columns:if compact{2}else{1},
    header:if compact{align(left,text(font:("Arial",)+latin-sans,size:9pt,weight:"bold")[Journal of Information Processing])}else{none},
    numbering:"1",number-align:right)
  set columns(gutter:7mm)
  set text(font:("Times New Roman",)+latin-serif,size:if compact{9pt}else{12pt},lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:if compact{3.64pt}else{15.6pt},spacing:if compact{3.64pt}else{15.6pt},justify:compact,first-line-indent:(amount:if compact{4.5pt}else{0pt},all:true))
  set heading(numbering:(..n)=>numbering(if n.pos().len()==1{"1."}else{"1.1"},..n.pos()))
  show heading:set text(weight:"bold",size:if compact{9pt}else{12pt})
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:7pt,below:4.5pt,sticky:true)
  show heading.where(level:1):set text(size:if compact{11pt}else{14pt})
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if compact{8pt}else{11pt})
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:if compact{8pt}else{11pt})
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:if compact{8pt}else{10pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let named-units()={
    set text(size:if compact{8pt}else{11pt})
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    for (i,u) in orgs.enumerate(){block(width:100%,[#(i+1) #u])}
    for a in authors{if has(a.at("email",default:"")){block(width:100%,[#if a.at("corresponding",default:false){[a) ]}#a.name: #a.email])}}
    if has(g("membership")){block(width:100%,[#strong[IPSJ membership:] #g("membership")])}
    if has(g("correspondence_address")){block(width:100%,[#strong[Address:] #g("correspondence_address")])}
    if has(g("correspondence_phone")){block(width:100%,[#strong[Telephone:] #g("correspondence_phone")])}
    if has(g("correspondence_email")){block(width:100%,[#strong[Email:] #g("correspondence_email")])}
    if has(s("contact-details")){s("contact-details")}
  }
  let has-units=not meta.is_blind and (orgs.len()>0 or authors.any(a=>has(a.at("email",default:""))) or has(g("membership")) or has(g("correspondence_address")) or has(g("correspondence_email")) or has(g("correspondence_phone")) or has(s("contact-details")))
  let abstract()={
    set par(first-line-indent:0pt,justify:true,leading:if compact{2pt}else{15.6pt},spacing:if compact{7pt}else{15.6pt})
    set text(size:if compact{8pt}else{12pt})
    if has(s("abstract")){block(width:100%,[#text(font:("Arial",)+latin-sans,weight:"bold",style:"italic")[Abstract:] #s("abstract")])}
    if keywords.len()>0{block(width:100%,above:8pt,[#text(font:("Arial",)+latin-sans,weight:"bold",style:"italic")[Keywords:] #keywords.join(", ")])}
  }
  let front()={
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    if has(meta.title){block(width:100%,below:10pt,align(center,text(size:18pt,weight:"bold",meta.title)))}
    if authors.len()>0{block(width:100%,below:9pt,align(center,text(size:12pt,names)))}
    let datums=(("Received",g("received")),("Accepted",g("accepted"))).filter(x=>has(x.at(1)))
    if datums.len()>0{block(width:100%,below:11pt,align(center,text(font:("Arial",)+latin-sans,size:7pt,datums.map(x=>x.at(0)+": "+x.at(1)).join(", "))))}
    pad(x:18mm,abstract())
  }
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let children=a.fields().at("children",default:(a,))
    if not children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix]}
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    a;parbreak()
  }
  let bib()={
    let b=s("bibliography");let m=s("bib_manual")
    if has(b) or has(m){
      heading(numbering:none)[References]
      if has(b){render-bib(b,size:if compact{8pt}else{12pt},leading:if compact{3pt}else{15.6pt},entry-spacing:if compact{3pt}else{15.6pt},hanging-indent:13pt)}else{m}
    }
  }
  if compact{
    if has(meta.title) or authors.len()>0 or has(s("abstract")) or keywords.len()>0{
      place(top,scope:"parent",float:true,front())
    }
    if has-units{
      context {
        let unit-body=block(width:100%,stroke:(top:.4pt),inset:(top:3pt),named-units())
        if measure(unit-body,width:84.5mm).height < 150pt{
          place(bottom,float:true,unit-body)
        }else{unit-body}
      }
    }
    s("body");parbreak()
    if not meta.is_blind{section("acknowledgements","Acknowledgments")}
    bib()
    appendix()
    section("figures","Figures")
    section("tables","Tables")
    if not meta.is_blind{section("author-biographies","Author biographies")}
  }else{
    if has(meta.title){block(width:100%,strong(meta.title))}
    if authors.len()>0 or has-units{
      pagebreak(weak:true)
      if authors.len()>0{block(width:100%,names)}
      if has-units{named-units()}
    }
    if has(s("abstract")) or keywords.len()>0{pagebreak(weak:true);abstract()}
    if has(s("body")){pagebreak(weak:true);s("body")}
    if not meta.is_blind and has(s("acknowledgements")){pagebreak(weak:true);section("acknowledgements","Acknowledgments")}
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);bib()}
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    if has(s("figures")){pagebreak(weak:true);section("figures","Figures")}
    if has(s("tables")){pagebreak(weak:true);section("tables","Tables")}
    if not meta.is_blind and has(s("author-biographies")){pagebreak(weak:true);section("author-biographies","Author biographies")}
  }
}
