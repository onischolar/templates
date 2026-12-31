#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let alt-required(values,title)={
    let cap=number-text(title)
    let missing(x)=x==none or x=="" or x==cap
    let a=values.filter(x=>not missing(x)).dedup()
    if a.len()>0{block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] #a.join("; ")])}
    if values.len()==0 or values.any(missing){block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] Add a description of this image for accessibility.])}
  }

  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named= not meta.is_blind and mode in ("title","complete","manuscript")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:9pt,spacing:12pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:8pt,spacing:12pt)
  show heading:set block(width:100%,above:18pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,{
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering). ])}
    c.body
  }))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:e=>e
  show raw.where(block:true):oni-raw-block
  set quote(quotes: false)
  show quote.where(block:true):set block(inset:(left:.5in,right:.5in))
  show quote.where(block:false):q=>[‘#q.body’]
  let title(t:meta.title)=if has(t){block(width:100%,below:12pt,sticky:true,strong(t))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let notice(c)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",c))
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:9pt,entry-spacing:9pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let alts(c)={
    if c.func()==image{
      let a=c.at("alt",default:none)
      (a,)
    }else if c.has("children"){c.children.map(alts).flatten()}
    else if c.has("body"){alts(c.body)}
    else{()}
  }
  let alt-caption(c,title)=alt-required(alts(c),title)
  show figure.where(kind:image):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let piece={
      p.body
      v(figure.gap,weak:true)
      p.captions
      alt-caption(p.body,p.title)
      if p.note!=none{block(above:4pt,text(size:10pt,p.note))}
      p.footnotes
    }
    if f.placement==none{piece}else{place(f.placement,scope:f.scope,float:true,piece)}
  }
  let titlepage()={
    title()
    if named{
      for a in people{
        block(width:100%,sticky:true,strong(a.name))
        let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
        if units.len()>0{block(units.join("; "))}
        for (lab,v) in (("Address",a.at("address",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:""))){if has(v){block([#lab: #v])}}
        if a.at("corresponding",default:false){block([Corresponding author])}
      }
      if has(g("author_countries")){block([Author countries: #g("author_countries")])}
      for (lab,k) in (("Contact details","contact-details"),("Author note","author-note"),("Author contributions","author-contributions"),("Acknowledgements","acknowledgements"),("Conflict of interest","conflicts"),("Ethics approval","ethics"),("Funding","funding")){sect(lab,k)}
    }
  }
  let strip-notes(x)=if has(x){
    if x.has("children"){x.children.filter(y=>y.func()!=footnote).join()}else if x.func()!=footnote{x}
  }
  let appendix(export:false)=if available("appendix"){
    let a=s("appendix")
    let ch=if a.has("children"){a.children}else{(a,)}
    let cuts=range(ch.len()).filter(i=>ch.at(i).func()==heading and ch.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if not export{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:ch.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>if not export{block(width:100%,above:18pt,below:10pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))}
        if cuts.len()==0 and not export{heading(level:1,[Appendix])}
        if export{strip-notes(ch.slice(start,end).join())}else{ch.slice(start,end).join()}
      }
    }
  }
  // Capture only displays for the two accepted-article files, preserving original elements and notes.
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    [#metadata((kind:f.kind,n:numbering(f.numbering,fnum(f)),body:p.body,title:p.title,note:p.note,translated:p.translated,supplement:f.supplement))<jrs-display>]
  }
  let record-table(t)=[#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,supplement:[Table]))<jrs-display>]
  let record-only()={
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
    show text:_=>[]
    show heading:_=>[]
    show math.equation:_=>[]
    show raw:_=>[]
    show line:_=>[]
    show quote:_=>[]
    show footnote:_=>[]
    show ref:_=>[]
    show figure.where(kind:image):set figure(alt:"Separate figure")
    show figure.where(kind:table):set figure(alt:"Separate table")
    show figure.where(kind:image):record
    show figure.where(kind:table):record
    show table:t=>record-table(t)
    strip-notes(s("body"))
    strip-notes(s("tables"))
    strip-notes(s("figures"))
    appendix(export:true)
  }
  let displays(k)=context{
    let items=query(<jrs-display>).map(x=>x.value).filter(x=>x.kind==k)
    if items.len()==0{notice([No matching displays in this manuscript.])}
    for (i,p) in items.enumerate(){
      if i>0{pagebreak(weak:true)}
      {
        show footnote.entry:e=>e
        set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
        if p.title!=none{
          set figure(supplement:p.supplement,numbering:n=>p.n)
          oni-figure(p.body,kind:k,caption:p.title,note:p.note,caption-en:p.translated)
        }else{
          if k==table{p.body}else{align(center,p.body);alt-caption(p.body,p.title)}
          if p.note!=none{block(above:4pt,p.note)}
        }
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="tables" or mode=="figures"{
    record-only()
    title(t:if mode=="tables" {[Tables]}else{[Figures]})
    displays(if mode=="tables"{table}else{image})
  }
  else if mode=="supplement"{
    title(t:[Supplementary data])
    title()
    if available("supplement"){s("supplement")}else{s("body");appendix()}
    refs()
  }
  else{
    if named and (people.len()>0 or ("contact-details","author-note","author-contributions","acknowledgements","conflicts","ethics","funding").any(available)){titlepage();pagebreak(weak:true)}
    title()
    sect("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:8pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
    s("body")
    s("tables")
    s("figures")
    sect("AI disclosure statement","ai-disclosure")
    if named and available("data-availability"){sect("Data availability","data-availability")}
    else{sect("Data availability","data-availability-blind")}
    sect("Ethics statement","ethics-blind")
    refs()
    appendix()
    if mode=="complete"{sect("Supplementary data","supplement")}
    else if available("supplement"){notice([Supplementary data are not included in this manuscript. Select Separate supplementary data to export them.])}
  }
}
