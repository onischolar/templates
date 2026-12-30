#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)")
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let notice(c)=block(width:100%,above:8pt,text(size:10pt,style:"italic",c))
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      for (lab,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#lab: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
    sect("Contact details","contact-details");sect("Present address details","present-address");sect("Biographical sketch","author-biography")
  }
  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{if not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()){e}}
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      for e in entries{block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#str(e.index). #e.body])}
      if available("notes"){s("notes")}
    }
  }
  let refs(all:false)=if (all and available("bibliography")) or available("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References]
    if all and available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if available("appendix"){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:15.6pt,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  let declarations()={
    let suffix=if named{""}else{"-blind"}
    for (lab,k) in (("Conflicts of interest","conflicts"),("Ethics approval","ethics"),("Data availability","data-availability"),("AI use disclosure","ai-declaration")){sect(lab,k+suffix)}
    if named{
      sect("Consent to participate","consent-participate")
      sect("Acknowledgments","acknowledgements");sect("Funding","funding");sect("Author contributions","author-contributions")
    }else{sect("Consent to participate","consent-blind")}
  }
  let titlepage()={
    title();ident();sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join("; ")])}
    if has(g("word_count")){block(width:100%,[Word count: #g("word_count")])}
  }
  if mode=="title"{titlepage()}
  else if mode=="supplement"{title(t:[Supplementary material]);title();if available("supplement"){s("supplement")}else{s("body")};refs(all:true)}
  else{
    {
      show footnote:it=>context{
        endnote-counter.step()
        context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
      }
      titlepage()
      if available("body"){pagebreak(weak:true);s("body")}
      s("tables");s("figures")
      declarations()
      appendix()
    }
    endnotes()
    refs(all:mode=="complete")
    if available("supplement"){
      if mode=="complete"{pagebreak(weak:true);sect("Supplementary material","supplement")}
      else{notice([Supplementary material is supplied as a separate supporting file.])}
    }
  }
}
