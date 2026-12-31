#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let mode=m("document_part",default:"manuscript")
  let title=m("title")
  let lang="en"
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=if m("line_spacing",default:"1.5")=="2"{15.6pt}else{8.7pt}
  set par(justify:false,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:22pt,below:lead,sticky:true)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image{oni-figure-layout(p)}else{
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none{block(above:6pt,align(left,p.note))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let field(label,v)=if has(v){block(width:100%,sticky:true,strong(label));v;parbreak()}
  let title-page()={
    block(width:100%,m("article_type",default:"Original Article"))
    if has(title){block(width:100%,sticky:true,text(size:12pt,weight:"bold",title))}
    if has(m("subtitle")){block(width:100%,sticky:true,m("subtitle"))}
    let affiliations=people.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)).flatten().dedup()
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>{
        let inds=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).map(u=>str(affiliations.position(af=>af==u)+1))
        [#a.name#if inds.len()>0{super(inds.join(","))}#if a.at("corresponding",default:false){super("*")}]
      }).join(", "))
      for (i,af) in affiliations.enumerate(){block(width:100%,[#super(str(i+1)) #af])}
      for a in people{
        if has(a.at("email",default:"")){block(width:100%,[#a.name: #a.email])}
        if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
      }
    }
    if has(m("running_head")){block(width:100%,[Running title: #m("running_head")])}
  }
  let abstracts()={
    if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){
      block(width:100%,sticky:true,strong[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,key) in (([Background and Aims],"abstract-background"),([Methods],"abstract-methods"),([Key Results],"abstract-results"),([Conclusions],"abstract-conclusions")){
        if has(s(key)){[- #strong(label) #s(key)];parbreak()}
      }
    }
    let ks=m("keywords_list",default:())
    if ks.len()>0{block(width:100%,[#strong[Keywords:] #ks.join(", ")])}
  }
  let appendix()={
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        context block(width:100%,sticky:true,[Appendix #counter(heading).display("A") #h.body])
      }
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
  }
  let capture(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<aob-art>])
      if not source-only{
        block(width:100%,if f.kind==table{[\[Insert #f.supplement #n here; the table is included at the end of the manuscript.\]]}else{if mode=="manuscript"{[\[#f.supplement #n is included at the end of this file.\]]}else{[\[#f.supplement #n is included in the separate Figures export.\]]}})
      }
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<aob-art>#if not source-only{block(width:100%,[\[This table is included at the end of the manuscript.\]])}])
    }
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<aob-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let replay(kind,legends:false,images-only:false)=context{
    for (i,item) in query(<aob-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if (i>0 or kind==table) and not legends{pagebreak(weak:true)}
      let cap=if has(item.num) or has(item.title){block(width:100%,above:8pt,below:6pt,sticky:kind==table,if kind==image{text(size:12pt,[#item.num. #item.title])}else{[#strong(item.num). #item.title]})}else{none}
      if kind==table and legends{cap}else if kind==table{cap;item.body}
      else if legends{cap}
      else{v(6pt);align(center,item.body);if not images-only{cap}}
      if not images-only{
        if kind==image{alt-line(meaningful-alt(item.body,item.title))}
        if has(item.translated){block(width:100%,item.translated)}
        if has(item.note){block(width:100%,item.note)}
        if has(item.footnotes){item.footnotes}
      }
    }
  }
  let section(label,k)=if has(s(k)){heading(numbering:none,label);s(k)}
  let main-body()={
    section([Introduction],"introduction")
    section([Materials and Methods],"methods")
    section([Results],"results")
    section([Discussion],"discussion")
    s("body")
  }
  let source()={main-body();s("figures");s("tables");appendix()}
  let mandatory(label,v)={
    block(width:100%,sticky:true,strong(label))
    if has(v){v;parbreak()}
  }
  let statements()={
    if has(s("supplement-information")) or has(s("supplement")) {
      field([Supplementary Information],s("supplement-information"))
      if has(s("supplement")){
        if mode in ("manuscript","complete"){block(width:100%,[Supplementary material is included at the end of this file.])}
        else{block(width:100%,[Supplementary material is included in the separate Supplement export.])}
      }
    }
    mandatory([Funding],if blind{none}else{s("funding")})
    let ci=if blind{s("competing-interests-blind")}else{s("competing-interests")}
    mandatory([Conflicts of Interest],if has(ci){ci}else if m("no_competing_interests",default:false){[The authors declare no conflicts of interest.]}else{none})
    mandatory([Author Contributions],if blind{none}else{s("author-contributions")})
    mandatory([AI Assistance],s("ai-declaration"))
    mandatory([Availability of Data and Materials],if blind{s("data-availability-blind")}else{s("data-availability")})
    mandatory([Acknowledgements],if blind{none}else{s("acknowledgements")})
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[Literature Cited])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:6mm)}
    else{s("bib_manual")}
  }
  if mode=="figures"{
    set footnote.entry(separator:none)
    title-page()
    replay(image)
    capture({s("abstract");for k in ("abstract-background","abstract-methods","abstract-results","abstract-conclusions"){s(k)};source()},source-only:true)
  }else if mode=="cover-letter"{
    title-page()
    field([Cover letter],s("cover-letter"))
    if not blind and has(s("cover-letter")){v(12pt);block(width:100%,[Corresponding author signature: #line(length:45mm)])}
  }else if mode=="supplement"{
    title-page()
    field([Supplementary material],s("supplement"))
  }else{
    title-page()
    if has(s("abstract")) or has(s("body")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions","introduction","methods","results","discussion").any(k=>has(s(k))){
      pagebreak(weak:true)
    }
    {
      set par.line(numbering:"1",numbering-scope:"document") if mode in ("manuscript","revision") and m("line_numbers",default:true)
      if mode=="complete"{abstracts()}else{capture(abstracts())}
      if has(s("body")) or ("introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true)}
      if mode=="complete"{source()}else{capture(source())}
      statements()
      refs()
      if mode=="complete"{
        field([Supplementary material],s("supplement"))
        if not blind{field([Cover letter],s("cover-letter"))}
      }else{
        context if query(<aob-art>).any(v=>v.value.kind==table){replay(table)}
        context if query(<aob-art>).any(v=>v.value.kind==image){
          pagebreak(weak:true)
          heading(numbering:none,[Figure legends])
          replay(image,legends:true)
          if mode=="manuscript"{pagebreak(weak:true);replay(image,images-only:true)}
        }
        if mode=="manuscript" and has(s("supplement")){pagebreak(weak:true);field([Supplementary material],s("supplement"))}
      }
    }
  }
}
