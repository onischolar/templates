#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:0pt)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:27.5mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:15.6pt,spacing:15.6pt,justify:true)
  set heading(numbering:none)
  show heading:set align(center)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(weight:"regular")
  show heading.where(level:1):h=>smallcaps(h)
  show heading.where(level:2):set align(center)
  show heading.where(level:3):set align(left)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:14.3pt,spacing:14.3pt)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  set figure(gap:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show: oni-figures
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:15.6pt,align(center,text(size:14pt,weight:"bold",meta.title)))}
  let ident()=if named{
    set par(first-line-indent:0pt,justify:false)
    set align(center)
    for (i,a) in people.enumerate(){
      smallcaps(a.name)
      if people.len()>1{super(numbering("a",i+1))}
      if i==0 and (available("acknowledgements") or available("ai-declaration")){
        footnote(numbering:_=>"*")[#s("acknowledgements") #s("ai-declaration")]
      }
      if i < people.len()-1{[; ]}
    }
    parbreak()
    for (i,a) in people.enumerate(){
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let ad=a.at("address",default:"")
      let current=a.at("present_address",default:"")
      if units.len()>0 or has(ad) or has(current){
        block(width:100%,text(style:"italic",[#if people.len()>1{super(numbering("a",i+1))} #units.join("; ") #if has(ad){ad} #if has(current){[Present address: #current]}]))
      }
      let email=a.at("email",default:"")
      if has(email){block(width:100%,text(size:10pt,email))}
      let phone=a.at("phone",default:"")
      let orcid=a.at("orcid",default:"")
      if has(phone) or has(orcid) or a.at("corresponding",default:false){
        block(width:100%,text(size:10pt,[#if has(phone){[Telephone: #phone]} #if has(orcid){[ORCID: #orcid]} #if a.at("corresponding",default:false){[Corresponding author]}]))
      }
    }
    sect("Contact details","contact-details")
    sect("Present address details","present-address")
  }
  let abstract()={
    if available("abstract"){heading(numbering:none)[Abstract];{set text(size:11pt);set par(leading:14.3pt,spacing:14.3pt);s("abstract");parbreak()}}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let declarations()={
    if named{sect("Author contributions","author-contributions");sect("Funding","funding")}
    for (lab,k) in (("Ethics statement","ethics"),("Data availability","data-availability")){
      sect(lab,if named{k}else{k+"-blind"})
    }
    if not named{sect("AI use disclosure","ai-declaration-blind")}
    let co=if named{"conflicts"}else{"conflicts-blind"}
    if available(co){block(width:100%,[*Competing interests:* #s(co)])}
  }
  let refs()=if available("bibliography") or available("bib_manual") or available("newspapers") or available("interviews"){
    heading(numbering:none)[References]
    set text(size:11pt)
    let entries=s("bib_entries")
    let ordinary=entries.filter(e=>e.type not in ("interview","article-newspaper"))
    if available("bib_manual"){s("bib_manual")}
    if ordinary.len()>0{oni-bib-default(mode:"hanging",entries:ordinary,hanging-indent:0.5cm,leading:14.3pt,entry-spacing:14.3pt)}
    for (lab,kinds,slot) in (("Newspapers and magazines",("article-newspaper",),"newspapers"),("Interviews",("interview",),"interviews")){
      let group=entries.filter(e=>e.type in kinds)
      if group.len()>0 or available(slot){
        heading(level:2,numbering:none,lab)
        if group.len()>0{oni-bib-default(mode:"hanging",entries:group,hanging-indent:0.5cm,leading:14.3pt,entry-spacing:14.3pt)}
        if available(slot){s(slot)}
      }
    }
  }
  let appendices()=if available("appendix"){
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:parts.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        if cuts.len()==0{heading([])}
        parts.slice(start,stop).join()
      }
    }
  }
  let nc=counter("submission-endnote")
  set footnote.entry(separator:none,gap:13pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(n=>n.value.origin==e.note.location()) and not query(<jmas-source-note>).any(m=>m.value==e.note.location()){e}}
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      heading(numbering:none)[Notes]
      set text(size:10pt)
      set par(first-line-indent:(amount:5mm,all:true),leading:13pt,spacing:13pt)
      for e in entries{block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#(str(e.index)+".") #e.body])}
      if available("notes"){s("notes")}
    }
  }
  let flow()={
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    let body=s("body")
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let p=parts.position(h=>h.func()==heading and number-text(h.body).match(regex("(?i)^(methods?|methodology|research methods?)$"))!=none)
    if not available(key){body}
    else if p==none{body;sect("Research methodology",key)}
    else{
      let d=parts.at(p).at("depth",default:1)
      let end=parts.slice(p+1).position(h=>h.func()==heading and h.at("depth",default:1)<=d)
      let stop=if end==none{parts.len()}else{p+1+end}
      parts.slice(0,stop).join();block([*AI use in methods:* #s(key)]);parts.slice(stop).join()
    }
    s("tables");s("figures");appendices()
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let legend=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(a=>has(a) and (legend==none or a.replace(regex("[[:space:]]+")," ")!=number-text(legend).replace(regex("[[:space:]]+")," "))).dedup()
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:original,caption:legend,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if descriptions.len()>0{descriptions.join("; ")}else{none}))<jmas-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,align(center,if f.kind==table{[Table #n appears after the references.]}else{[Figure #n is supplied separately.]}))}
      }else if not source-only{f}
    }
    show table:t=>if not source-only{pdf.artifact([#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<jmas-art>#block(width:100%,align(center,[Table appears after the references.]))])}
    if source-only{
      set figure(alt:"Source element")
      show text:none
      show raw:none
      show image:none
      show line:none
      set heading(bookmarked:false)
      show heading:none
      show table:none
      show quote:q=>q.body
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jmas-source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      show pagebreak:none
      body
    }else{body}
  }
  let art(kind,display:false)=context{
    let items=query(<jmas-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()>0{heading(numbering:none,if kind==table{[Tables]}else if display{[Figures]}else{[Figure legends]})}
    for (i,x) in items.enumerate(){
      if kind==table{
        if i>0{pagebreak(weak:true)}
        if x.caption!=none or x.n!=none{block(width:100%,sticky:true,[*Table#if x.n!=none{[ #x.n]}.* #x.caption])}
        block(width:100%,breakable:true,x.body)
      }else if display{
        if i>0{pagebreak(weak:true)}
        figure(x.body,kind:image,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)
      }else if x.caption!=none{block(width:100%,[#strong[Figure#if x.n!=none{[ #x.n]}.] #x.caption])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{sect("Additional figure legends","figure-legends")}
  }
  if mode=="title"{title();ident();abstract()}
  else if mode=="cover"{if named{title();ident();sect("Cover letter","cover-letter")}}
  else if mode=="figures"{capture(flow(),source-only:true);art(image,display:true)}
  else if mode=="references"{refs()}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption")}
  else{
    title();ident();abstract()
    {
      show footnote:it=>context{
        nc.step()
        context{let i=nc.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
      }
      capture(flow())
    }
    declarations()
    endnotes()
    context if query(<jmas-art>).len()>0{block(width:100%,text(style:"italic",[Tables and figure legends follow the references. Figures are supplied separately.]))}
    refs()
    art(table);art(image,display:mode=="complete")
    if mode=="complete"{sect("Supplementary material","supplement");sect("Supplementary captions","supplementary-caption");if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block(width:100%,text(style:"italic",[Supplementary material is supplied separately.]))}
      if named and available("cover-letter"){block(width:100%,text(style:"italic",[The cover letter is supplied separately.]))}
    }
  }
}
