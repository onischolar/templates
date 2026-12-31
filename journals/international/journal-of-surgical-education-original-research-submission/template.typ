#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let complete=mode=="complete"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:18pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:6):set text(weight:"regular")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:e=>context{if mode!="figures" and not query(<jse-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("jse-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jse-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<jse-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    block(width:100%,sticky:true,below:6pt,align(left,p.captions))
    table-body(p.body)
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let sec(label,k)=if has(s(k)){
    heading(numbering:none,label)
    s(k)
    parbreak()
  }
  let title(t:meta.title)=if has(t){block(width:100%,below:12pt,sticky:true,text(size:18pt,weight:"bold",t))}
  let front()={
    title()
    if authors.len()>0{
      let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let all=authors.map(units).flatten().dedup()
      let co=authors.find(a=>a.at("corresponding",default:false))
      if co==none{co=authors.find(a=>has(a.at("email",default:"")))}
      let moved=authors.filter(a=>has(a.at("present_address",default:"")))
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",all.position(x=>x==u)+1)).join(","))}#if co!=none and a==co{super("*")}#if has(a.at("present_address",default:"")){super(str(moved.position(x=>x==a)+1))}]).join(", "))
      for (i,u) in all.enumerate(){block([#super(numbering("a",i+1)) #u])}
      if co!=none {
        block([*Corresponding author:* #co.name#if has(co.at("email",default:"")){[, #link("mailto:"+co.email,co.email)]}])
        if has(co.at("address",default:"")){block(co.address)}
      }
      for (i,a) in moved.enumerate(){block([#super(str(i+1)) Present address: #a.present_address])}
    }
    if named {
      s("contact-details")
      if has(meta.at("correspondence_address",default:"")){block([Correspondence address: #meta.correspondence_address])}
    }
    if has(meta.at("word_count",default:"")){block([*Word count:* #meta.word_count])}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let abstract()={
    let pairs=(([Objective],"abstract-objective"),([Design],"abstract-design"),([Setting],"abstract-setting"),([Participants],"abstract-participants"),([Results],"abstract-results"),([Conclusions],"abstract-conclusions"))
    if pairs.any(x=>has(s(x.last()))) or has(s("abstract")){
      heading(numbering:none)[Abstract]
      for (label,key) in pairs {
        if pairs.any(x=>has(s(x.last()))){
          block(width:100%,[*#label:* #s(key)])
        }
      }
      if has(s("abstract")){s("abstract")}
    }
  }
  let title-declarations()=if named{
    sec([Acknowledgments],"acknowledgements")
    sec([Declaration of competing interests],"conflicts")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let parts=doc.fields().at("children",default:(doc,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    counter(heading).update(0)
    for i in range(count){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      for c in (figure.where(kind:table),figure.where(kind:image),math.equation){counter(c).update(0)}
      {
        set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:18pt,below:10pt,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading[Appendix]}
        parts.slice(start,end).join()
      }
    }
  }
  let body()={s("body");s("tables");s("figures");appendix()}
  let artwork-marker(f,hidden:false)=context{
    let p=oni-parts(f)
    let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let r=(n:n,body:if p==none{f.body}else{p.body},title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes})
    pdf.artifact([#metadata(r)<jse-art>])
    if not hidden{
      block(width:100%,above:6pt,below:6pt,sticky:true,align(left,[*Figure #n.* #if title!=none{title}]))
      r.note
      r.translated
      r.footnotes
      block(width:100%,below:6pt,align(left,text(style:"italic",size:10pt,[Figure #n is supplied as a separate original artwork file.])))
    }
  }
  let capture()={
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,pagebreak,raw,quote,line,rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jse-hidden-note>])}
    show figure.where(kind:image):f=>artwork-marker(f,hidden:true)
    show figure.where(kind:table):none
    show table:none
    pdf.artifact(body())
  }
  let artwork()=context{
    for (i,r) in query(<jse-art>).map(x=>x.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,r.body)
      block(width:100%,above:6pt,[*Figure #r.n.* #if r.title!=none{r.title}])
      r.translated
      r.note
      r.footnotes
    }
  }
  let other(k,label)=if has(s(k)){
    if complete{pagebreak(weak:true);sec(label,k)}
    else{block(width:100%,above:6pt,text(size:10pt,style:"italic",[#label #if k=="highlights"{[are]}else{[is]} supplied as a separate file.]))}
  }
  let declarations()={
    if named{
      sec([CRediT authorship contribution statement],"author-contributions")
      sec([Funding],"funding")
      sec([Ethics statement],if has(s("ethics")){"ethics"}else{"ethics-blind"})
      sec([Consent to participate],if has(s("consent-participate")){"consent-participate"}else{"consent-participate-blind"})
      sec([Consent for publication],if has(s("consent-publication")){"consent-publication"}else{"consent-publication-blind"})
      sec([Data availability],if has(s("data-availability")){"data-availability"}else{"data-availability-blind"})
      sec([Collaborative author group],"study-group")
      sec([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],if has(s("ai-declaration")){"ai-declaration"}else{"ai-declaration-blind"})
    }else{
      sec([Ethics statement],"ethics-blind")
      sec([Consent to participate],"consent-participate-blind")
      sec([Consent for publication],"consent-publication-blind")
      sec([Data availability],"data-availability-blind")
      sec([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],"ai-declaration-blind")
    }
  }
  if mode=="title"{front();title-declarations()}
  else if mode=="highlights"{title(t:[Highlights]);s("highlights")}
  else if mode=="abstract"{abstract()}
  else if mode=="cover"{title(t:[Cover letter]);if named{s("cover-letter")};if has(meta.at("word_count",default:"")){block([*Word count:* #meta.word_count])}}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");sec([Supplementary file captions],"supplementary-caption");refs()}
  else if mode=="conflicts"{title(t:[Declaration of competing interest]);if named{s("conflicts")}}
  else if mode=="figures"{
    title(t:[Artwork checking copy])
    set footnote.entry(separator:none)
    capture()
    artwork()
    sec([Additional figure captions],"figure-legends")
  }
  else{
    front()
    if complete{title-declarations()}
    else if named and (has(s("acknowledgements")) or has(s("conflicts"))){
      block(width:100%,above:6pt,text(size:10pt,style:"italic",[Acknowledgments and competing interests are supplied on the separate title page.]))
    }
    if has(s("body")) or has(s("abstract")) or ("abstract-objective","abstract-design","abstract-setting","abstract-participants","abstract-results","abstract-conclusions").any(k=>has(s(k))){
      pagebreak(weak:true)
      abstract()
    }
    if complete{body()}else{
      show figure.where(kind:image):f=>artwork-marker(f)
      body()
    }
    sec([Additional figure captions],"figure-legends")
    declarations()
    refs()
    other("highlights",[Highlights])
    if named{other("cover-letter",[Cover letter])}
    other("supplement",[Supplementary material])
    if complete{sec([Supplementary file captions],"supplementary-caption")}
    else if has(s("supplementary-caption")){block(width:100%,above:6pt,text(size:10pt,style:"italic",[Supplementary captions accompany the separate supplement.]))}
  }
}
