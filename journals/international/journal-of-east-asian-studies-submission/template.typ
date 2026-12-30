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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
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
  let supp()=(s("supplement"),s("supplementary")).filter(has).join(parbreak())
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
      for k in ("address","email","phone","fax","orcid"){if has(a.at(k,default:"")){block(width:100%,a.at(k))}}
    }
    if has(g("short_title")){block(width:100%,[Short title: #g("short_title")])}
    if has(g("word_count")){block(width:100%,[Word count: #g("word_count")])}
    field([Contact details],"contact-details")
    field([Present address details],"present-address")
  }
  let cover()={
    title()
    if not named{return}
    identity()
    field([Author note],"author-note")
    field([AI use disclosure],"ai-declaration")
    if has(s("conflict-of-interest")){field([Competing interests],"conflict-of-interest")}else if g("conflict_status")=="none"{block([Competing interests: The author(s) declare none.])}
    if has(s("funding")){field([Financial support],"funding")}else if g("funding_status")=="none"{block([Financial support: This research received no specific grant from any funding agency, commercial or not-for-profit sectors.])}
    field([Acknowledgements],"acknowledgements")
    field([Author contributions],"author-contributions")
    field([Correspondence],"correspondence")
    field([Ethical statement],"ethics")
    field([Data availability],"data-availability")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
      if has(s("notes")){s("notes")}
    }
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
  if mode=="cover"{cover();return}
  if mode=="letter"{if named{title(t:[Cover letter]);identity();field([Cover letter],"cover-letter");field([AI use disclosure],"ai-declaration")};return}
  
  if mode=="supplement"{title(t:[Supplementary material]);flow(supp());field([Supplementary captions],"supplementary-caption");if has(supp()){refs()};return}
  title()
  identity()
  {
  show footnote:it=>context{
    endnote-counter.step()
    context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
  }
  field([Abstract],"abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  let body=s("body")
  let pieces=if not has(body){()}else if body.has("children"){body.children}else{(body,)}
  if has(s("introduction")){
    let first=pieces.position(x=>x.func()==heading)
    if first!=none and number-text(pieces.at(first).body).match(regex("(?i)^introduction$"))!=none{
      pieces.insert(first+1,parbreak()+s("introduction")+parbreak())
    }else{heading[Introduction];flow(s("introduction"))}
  }
  let ai=if named{"ai-methods"}else{"ai-methods-blind"}
  let mi=pieces.position(p=>p.func()==heading and p.at("depth",default:1)==1 and p.body in ([Methods],[Method],[Materials and Methods],[Methodology],[Research Methods]))
  if not has(s(ai)){flow(pieces.join())}
  else if mi!=none{flow(pieces.slice(0,mi+1).join());heading(level:2,numbering:none)[AI use in research];s(ai);flow(pieces.slice(mi+1).join())}
  else{flow(pieces.join());field([AI use in research],ai)}
  if has(s("conclusion")) or has(s("conclusions")){
    heading[Conclusion]
    flow((s("conclusion"),s("conclusions")).filter(has).join(parbreak()))
  }
  flow(s("tables"));flow(s("figures"))
  appendix()
  if named{
    field([Acknowledgements],"acknowledgements")
    if has(s("funding")){field([Financial support],"funding")}else if g("funding_status")=="none"{block([Financial support: This research received no specific grant from any funding agency, commercial or not-for-profit sectors.])}
  }
  let draft-ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
  field([AI use disclosure],draft-ai)
  if named{field([Author contributions],"author-contributions");field([Correspondence],"correspondence")}
  field([Ethical statement],if named{"ethics"}else{"ethics-blind"})
  field([Figure legends],"figure-legends")
  if named and has(s("conflict-of-interest")){field([Competing interests],"conflict-of-interest")}
  else if not named{field([Competing interests],"conflict-of-interest-blind")}
  if g("conflict_status")=="none" and not has(s(if named{"conflict-of-interest"}else{"conflict-of-interest-blind"})){block([Competing interests: The author(s) declare none.])}
  field([Data availability],if named{"data-availability"}else{"data-availability-blind"})
  }
  endnotes()
  refs()
  if mode=="complete"{
    if named{field([Author note],"author-note")}
    if has(supp()) or has(s("supplementary-caption")){pagebreak(weak:true);if has(supp()){heading(numbering:none)[Supplementary material];supp()};field([Supplementary captions],"supplementary-caption")}
    if named{field([Cover letter],"cover-letter")}
  }else{
    if has(supp()) or has(s("supplementary-caption")){block(width:100%,[Supplementary material is supplied as a separate file.])}
    if named and has(s("author-note")){block(width:100%,[The author note belongs on the separate title page.])}
    if named and has(s("cover-letter")){block(width:100%,[The cover letter is supplied separately.])}
  }
}
