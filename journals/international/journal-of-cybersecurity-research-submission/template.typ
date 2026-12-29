#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let meaningful-alt(values,title)=values.filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(title).replace(regex("[[:space:]]+")," ")).dedup()
  let graphic-alt(c) = {
    if c==none {return ()}
    if c.func()==image {return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let out=()
    for child in c.at("children",default:()){out+=graphic-alt(child)}
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  show: oni-figures.with(layout:p=>{
    if p.above{p.captions;v(4pt);p.body}else{p.body;v(4pt);p.captions}
    let alt=meaningful-alt(graphic-alt(p.body),p.title)
    if p.kind==image and (mode!="supplement" or alt.len()>0) {block(above:4pt,[#strong[Alt text:] #if alt.len()>0{alt.join("; ")}else{[Please add a description of this figure for readers who cannot see it.]}])}
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })

  let field(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let flow(x)=if has(x){x;parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(x=>x.name).filter(has).dedup()
      block(width:100%,sticky:true,strong(a.name))
      if units.len()>0{block(width:100%,units.join("; "))}
      if has(a.at("present_address",default:"")){block(width:100%,[Present address: #a.present_address])}
      if a.at("corresponding",default:false){block(width:100%,[Corresponding author])}
      for k in ("address","email","phone","orcid"){if has(a.at(k,default:"")){block(width:100%,a.at(k))}}
    }
    field([Contact details],"contact-details")
    field([Present address details],"present-address")
    if has(g("correspondence_address")){block([Correspondence: #g("correspondence_address")])}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
    pdf.artifact([#metadata((number:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    block(width:100%,[Table #n is presented after the references.])
  }
  let bare(t)=pdf.artifact([#metadata((number:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<submission-art> #text[An unnumbered table is presented after the references.]])
  let cover()={
    title()
    if not named{return}
    identity()
    field([Cover letter],"cover-letter")
    field([AI use disclosure],"ai-declaration")
    field([Competing interests],"conflict-of-interest")
    field([Funding],"funding")
    field([Acknowledgements],"acknowledgements")
    field([Author biography],"author-biography")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()={
    let ap=s("appendix")
    if not has(ap){return}
    let pieces=if ap.has("children"){ap.children}else{(ap,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  if mode=="cover"{if named{cover()}else{title(t:[Cover letter])};return}
  
  if mode=="supplement"{title(t:[Supplementary material]);appendix();flow(s("supplement"));field([Supplementary captions],"supplementary-caption");refs();return}
  title()
  identity()
  if named and has(s("author-position")){block(width:100%,[Author positions#footnote(numbering:n=>"*",s("author-position"))])}
  if has(g("word_count")){block([Word count: #g("word_count")])}
  if has(s("abstract")) or has(s("body")){pagebreak(weak:true);counter(footnote).update(0)}
  {
  field([Abstract],"abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  field([Specialized section summary],"specialized-summary")
  let body=s("body")
  let pieces=if not has(body){()}else if body.has("children"){body.children}else{(body,)}
  if has(s("introduction")){
    let first=pieces.position(x=>x.func()==heading)
    if first!=none and number-text(pieces.at(first).body).match(regex("(?i)^introduction$"))!=none{
      pieces.insert(first+1,parbreak()+s("introduction")+parbreak())
    }else{heading[Introduction];flow(s("introduction"))}
  }
  {
  show figure.where(kind:table):record
  show table:bare
  flow(pieces.join())
  if has(s("conclusion")) or has(s("conclusions")){
    heading[Conclusion]
    flow((s("conclusion"),s("conclusions")).filter(has).join(parbreak()))
  }
  flow(s("tables"));flow(s("figures"))
  appendix()
  }
  if named{field([Acknowledgements],"acknowledgements");field([Funding],"funding")}
  if named{field([Author contributions],"author-contributions");field([Correspondence],"correspondence")}
  field([Ethical statement],if named{"ethics"}else{"ethics-blind"})
  field([Figure legends],"figure-legends")
  field([Conflicts of interest],if named{"conflict-of-interest"}else{"conflict-of-interest-blind"})
  field([Data availability],if named{"data-availability"}else{"data-availability-blind"})
  field([AI use disclosure],if named{"ai-declaration"}else{"ai-declaration-blind"})
  }
  context{if query(<submission-art>).any(x=>x.value.number==none){block(width:100%,[Unnumbered tables are also presented after the references.])}}
  refs()
  context{
    let items=query(<submission-art>).map(x=>x.value)
    for p in items{
      pagebreak(weak:true)
      if p.number!=none{block(width:100%,sticky:true,[#strong[#p.supplement #p.number.] #p.title])}
      align(center,p.body)
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      if p.footnotes!=none{p.footnotes}
    }
  }
  if mode=="complete"{
    if has(s("supplement")) or has(s("supplementary-caption")){pagebreak(weak:true);field([Supplementary material],"supplement");field([Supplementary captions],"supplementary-caption")}
    if named and (has(s("cover-letter")) or has(s("ai-declaration"))){field([Cover letter],"cover-letter");field([AI use disclosure],"ai-declaration")}
  }else{
    if has(s("supplement")) or has(s("supplementary-caption")){block(width:100%,[Supplementary material is supplied as a separate file.])}
    if named and (has(s("cover-letter"))){block(width:100%,[A cover letter is supplied separately.])}
  }
}
