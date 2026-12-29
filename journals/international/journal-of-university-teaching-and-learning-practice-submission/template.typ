#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset: (left:.5in,right:.5in))
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none, "", [], (), [ ])
  let mode=m("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let affiliations(a)=a.at("affiliation_list",default:()).map(x=>x.name).filter(has).dedup()
  let units=people.map(affiliations).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(top:72pt,bottom:56.7pt,left:72pt,right:72pt),numbering:"1",number-align:bottom+right)
  set page(paper:"a4",margin:1in,numbering:none) if mode=="cover"
  set text(font:("Arial",)+latin-sans,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:3.55pt,spacing:9.55pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:21.55pt,below:9.55pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>context{
    if it.kind in (table,image){
      block(width:100%,sticky:true,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))
    }else{it}
  }
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:3.55pt,spacing:3.55pt)
  show footnote.entry:set text(size:10pt)
  set math.equation(numbering:"(1)")
  let flow(x)=if has(x){x;parbreak()}
  let field(label,k)=if has(s(k)){heading(numbering:none,label);flow(s(k))}
  let front-label(label,value)=if has(value){
    block(width:100%,above:12pt,below:3pt,sticky:true,text(size:12pt,weight:"bold",label))
    {set text(size:10pt);set par(leading:(10pt*1.15*1.15-10pt),spacing:(10pt*1.15*1.15-10pt));flow(value)}
  }
  let title(t:meta.title)=if has(t){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",t))}
  let identity()=if named and people.len()>0{
    block(width:100%,below:0pt,people.map(a=>[#a.name#if affiliations(a).len()>0{super(affiliations(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(","))}]).join([, ]))
    if units.len()>0{block(width:100%,below:12pt,text(size:9pt,units.enumerate().map(((i,u))=>[#super(numbering("a",i+1)) #u]).join([; ])))}
  }
  let front()={
    title()
    identity()
    front-label([Abstract],s("abstract"))
    front-label([Practitioner Notes],s("practitioner-notes"))
    if meta.keywords_list.len()>0{front-label([Keywords],meta.keywords_list.join(", "))}
  }
  let cover()={
    set text(font:("Calibri",)+latin-sans,size:11pt)
    set par(leading:3.55pt,spacing:13.55pt)
    if not named{title(t:[Cover letter]);return}
    align(right,{
      if has(m("editor_addressee")){flow(m("editor_addressee"))}
      [Editor-in-Chief #linebreak() Journal of University Teaching and Learning Practice]
      if has(m("cover_date")){parbreak();m("cover_date")}
    })
    if has(m("editor_salutation")){flow(m("editor_salutation"))}
    flow(s("cover-letter"))
    for a in people.filter(a=>a.at("corresponding",default:false)){block(width:100%,[#strong(a.name) #linebreak() Corresponding author#if has(a.at("email",default:"")){linebreak();a.email}])}
  }
  let notes()={
    let fields=(("acknowledgements",[Acknowledgements]),("conflicts",[Conflicts of interest]),("funding",[Funding]),("ethics",[Ethics]),("ai-declaration",[AI use]),("author-contributions",[CRediT contributions]),("data-availability",[Data availability]))
    let values=fields.filter(x=>has(s(if named{x.first()}else{x.first()+"-blind"})))
    if values.len()>0{
      heading[Acknowledgements]
      for (k,label) in values{
        let value=s(if named{k}else{k+"-blind"})
        if k=="acknowledgements"{flow(value)}else{block(width:100%,[#strong(label): #value])}
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:3.55pt,entry-spacing:3.55pt,hanging-indent:.5in)}
    else{flow(s("bib_manual"))}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    flow(s("appendix"))
  }
  if mode=="cover"{cover();return}
  if mode=="appendix"{title(t:[Appendices]);appendix();flow(s("supplement"));field([Supplementary captions],"supplementary-caption");refs();return}
  front()
  let material=s("body")
  let chunks=if not has(material){()}else if material.has("children"){material.children}else{(material,)}
  if has(material) or has(s("introduction")) or has(s("conclusion")) or has(s("conclusions")) or has(s("tables")) or has(s("figures")){
    pagebreak(weak:true)
    if has(s("introduction")){
      let pos=chunks.position(x=>x.func()==heading and number-text(x.body).match(regex("(?i)^introduction$"))!=none)
      if pos!=none{chunks.insert(pos+1,parbreak()+s("introduction")+parbreak())}
      else{heading[Introduction];flow(s("introduction"))}
    }
    let extra=(s("conclusion"),s("conclusions")).filter(has).join(parbreak())
    let end=chunks.position(x=>x.func()==heading and number-text(x.body).match(regex("(?i)^conclusions?$"))!=none)
    if has(extra) and end!=none{chunks.insert(end+1,parbreak()+extra+parbreak())}
    flow(chunks.join())
    if has(extra) and end==none{heading[Conclusion];flow(extra)}
    flow(s("tables"));flow(s("figures"))
  }
  field([Figure captions],"figure-legends")
  if named{
    field([Correspondence],"correspondence")
    field([Contact details],"contact-details")
    field([Author note],"author-note")
    for a in people{
      if has(a.at("present_address",default:"")){block(width:100%,[#a.name — Present address: #a.present_address])}
    }
    field([Present address details],"present-address")
  }
  notes()
  refs()
  if mode=="complete" or m("approved_appendix",d:false){appendix()}else if has(s("appendix")){block(width:100%,[Appendices require prior editorial approval; export the separate appendix or complete manuscript to see this material.])}
  if mode=="complete"{flow(s("supplement"));field([Supplementary captions],"supplementary-caption");if named and has(s("cover-letter")){pagebreak(weak:true);cover()}}
  else{
    if has(s("supplement")) or has(s("supplementary-caption")){block(width:100%,[Supplementary material can be exported separately.])}
    if named and has(s("cover-letter")){block(width:100%,[A cover letter is supplied separately.])}
  }
}
