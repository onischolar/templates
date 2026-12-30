#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"manuscript")
  let hcr=g("hcr_initial",d:false)
  let named=not meta.is_blind
  let separate-private=hcr and mode=="complete" and named
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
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
  }
  let cover()=if named{
    title()
    identity()
    field([Cover letter],"cover-letter")
    field([AI use disclosure],"ai-declaration")
    if hcr{
      field([Author biography],"author-biography")
      field([Acknowledgments],"acknowledgements")
      field([Competing interests],"conflict-of-interest")
      field([Funding],"funding")
      field([Author contributions],"author-contributions")
      field([Ethical statement],"ethics")
      field([Data availability],"data-availability")
      field([Correspondence],"correspondence")
    }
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
      pagebreak(weak:true)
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
  if mode=="references"{title(t:[Reference checking copy]);refs();return}
  if mode=="supplement"{title(t:[Supplementary material]);flow(s("supplement"));field([Supplementary captions],"supplementary-caption");refs();return}
  title()
  if not separate-private{identity()}
  {
  show footnote:it=>context{
    endnote-counter.step()
    context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
  }
  if named and not separate-private{field([Author biography],"author-biography")}
  field([Abstract],"abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  if has(g("word_count")){block(width:100%,[Word count: #g("word_count")])}
  let body=s("body")
  let pieces=if not has(body){()}else if body.has("children"){body.children}else{(body,)}
  if has(s("introduction")){
    let first=pieces.position(x=>x.func()==heading)
    if first!=none and number-text(pieces.at(first).body).match(regex("(?i)^introduction$"))!=none{
      pieces.insert(first+1,parbreak()+s("introduction")+parbreak())
    }else{heading[Introduction];flow(s("introduction"))}
  }
  flow(pieces.join())
  if has(s("conclusion")) or has(s("conclusions")){
    heading[Conclusion]
    flow((s("conclusion"),s("conclusions")).filter(has).join(parbreak()))
  }
  flow(s("tables"));flow(s("figures"));appendix()
  if named and not separate-private{field([Acknowledgements],"acknowledgements");field([Funding],"funding")}
  if named and not separate-private{field([Author contributions],"author-contributions");field([Correspondence],"correspondence")}
  if not separate-private{field([Ethical statement],if named{"ethics"}else{"ethics-blind"})}
  field([Figure legends],"figure-legends")
  if not separate-private{field([Competing interests],if named{"conflict-of-interest"}else{"conflict-of-interest-blind"})}
  if not separate-private{field([Data availability],if named{"data-availability"}else{"data-availability-blind"})}
  if not named{field([AI use disclosure],"ai-declaration-blind")}else if hcr{field([AI use disclosure],"ai-declaration")}
  }
  endnotes()
  if mode=="complete"{refs()}else if has(s("bib_manual")){s("bib_manual");parbreak()}
  if mode=="complete"{
    if has(s("supplement")) or has(s("supplementary-caption")){pagebreak(weak:true);field([Supplementary material],"supplement");field([Supplementary captions],"supplementary-caption")}
    if named and (hcr or has(s("cover-letter")) or has(s("ai-declaration"))){pagebreak(weak:true);cover()}
  }else{
    if has(s("supplement")) or has(s("supplementary-caption")){block(width:100%,[Supplementary material is supplied as a separate file.])}
    if named and (has(s("cover-letter")) or has(s("author-biography"))){block(width:100%,[The cover letter and AI disclosure are supplied to the editors separately.])}
  }
}
