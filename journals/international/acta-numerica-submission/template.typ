#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let authors=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  let lead=2.05pt
  let pgap=13pt
  let short=if has(g("running_title")){g("running_title")}else{meta.title}
  let running=if has(g("running_author")) and not meta.is_blind{g("running_author")}else if authors.len()==1{authors.first().name}else if authors.len()>1{authors.first().name+" et al."}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:174mm,height:247mm,margin:(inside:18mm,outside:30mm,top:20mm,bottom:30mm),header-ascent:40%,footer:none,header:context {
    let p=counter(page).get().first()
    if p==1{text(size:9pt,style:"italic")[Acta Numerica]}else{set text(size:10pt);set par(leading:2pt)
      if calc.even(p){[#p #h(1fr)#running #h(1fr)]}
      else{[#h(1fr)#short #h(1fr)#p]}
    }
  })
  set text(font:latin-serif,size:10.9pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:pgap,justify:true,first-line-indent:(amount:10.9pt,all:false))
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:13pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(size:10.9pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:10.9pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  set figure(gap:6pt)
  show figure:set block(above:13pt,below:13pt)
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set text(size:10.9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:true)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:3pt))
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  let section(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k);parbreak()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:10.9pt)}
    else{s("bib_manual")}
  }
  let title()={
    block(width:100%,sticky:true,above:12pt,below:10pt,align(center,text(size:17.2pt,weight:"bold",meta.title)))
    for a in authors{
      let aff=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
      let addr=("department","address","location").map(k=>a.at(k,default:"")).filter(has).dedup()
      block(width:100%,above:8pt,below:10pt,breakable:true,align(center,{
        set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
        text(size:12pt,a.name)
        for u in aff{linebreak();text(size:10pt,style:"italic",u)}
        for u in addr{if not aff.any(x=>x==u){linebreak();text(size:10pt,style:"italic",u)}}
        if has(a.at("email",default:"")){linebreak();text(size:10pt,style:"italic")[E-mail: #a.email]}
        if has(a.at("orcid",default:"")){linebreak();text(size:10pt,style:"italic")[ORCID: #a.orcid]}
        for k in ("phone","fax","present_address","note"){if has(a.at(k,default:"")){linebreak();text(size:10pt,style:"italic",a.at(k))}}
      }))
    }
  }
  let numbered(doc,appendix:false)={
    let i=0
    let run=()
    let emit(items,i)=if items.len()>0{
      let prefix=if appendix{numbering("A",calc.max(1,i))}else{str(i)}
      set math.equation(numbering:n=>if i==0 and not appendix{[(#n)]}else{[(#prefix.#n)]})
      set figure(numbering:n=>if i==0 and not appendix{str(n)}else{[#prefix.#n]})
      items.join()
    }
    for x in doc.fields().at("children",default:(doc,)){
      if x.func()==heading and x.at("depth",default:1)==1 and x.at("numbering",default:"1")!=none{
        emit(run,i)
        run=()
        i+=1
        counter(math.equation).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        x
      }else{run.push(x)}
    }
    emit(run,i)
  }
  title()
  if part=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");refs();return}
  if has(s("abstract")){
    block(width:100%,inset:(x:12pt),above:24pt,below:12pt,{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:12pt)
      s("abstract")
    })
  }
  if has(g("msc_primary")) or has(g("msc_secondary")){
    block(width:100%,inset:(x:12pt),text(size:10pt)[2020 Mathematics Subject Classification: #if has(g("msc_primary")){[Primary #g("msc_primary")]}#if has(g("msc_secondary")){linebreak();[Secondary #g("msc_secondary")]}])
  }
  if meta.keywords_list.len()>0{block(width:100%,inset:(x:12pt),text(size:10pt)[Keywords: #meta.keywords_list.join(", ")])}
  if g("contents",d:true){outline(title:[CONTENTS],depth:1,indent:16pt)}
  if has(s("body")){numbered(s("body"))}
  s("figures")
  s("tables")
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1.",supplement:[Appendix])
      let ap=s("appendix")
      if not ap.fields().at("children",default:(ap,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1)[Appendix]}
      numbered(ap,appendix:true)
    }
  }
  if not meta.is_blind{
    section("acknowledgements","Acknowledgements")
    section("funding","Funding")
    section("author-contributions","Author contributions")
  }
  section(if meta.is_blind{"conflicts-blind"}else{"conflicts"},"Competing interests")
  section(if meta.is_blind{"data-availability-blind"}else{"data-availability"},"Data availability")
  section(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"},"AI declaration")
  refs()
  section("supplement-description","Supplementary material")
  if has(s("supplement")){
    if part=="complete"{section("supplement","Supplementary material")}
    else{block(text(style:"italic")[Supplementary material is supplied separately.])}
  }
}
