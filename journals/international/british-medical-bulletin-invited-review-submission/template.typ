#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-layout(p)=if p.kind!=image{oni-figure-layout(p)}else{
    oni-figure-layout((..p,note:none,footnotes:none))
    let values=image-alt-values(p.body).filter(a=>a not in (none,"") and a!=alt-plain(p.title)).dedup()
    block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}]))
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k)=slots.at(k,default:[])
  let m(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=m("document_mode")
  let authors=if named{meta.authors}else{()}
  let priv(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right,header:if has(m("short_title")){align(right,text(size:10pt,m("short_title")))}else{none})
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt)
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let sec(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let title()=if has(meta.title){block(below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8pt)}else{s("bib_manual")}
  }
  let title-page()={
    title()
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let all=authors.map(units).flatten().dedup()
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}]).join([, ]);parbreak()
      }
      for (i,u) in all.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Corresponding author],[#a.name; #a.at("email",default:"")])}
      pair([Postal address],m("correspondence_address"))
      pair([Telephone],m("correspondence_phone"))
      pair([Fax],m("correspondence_fax"))
      s("correspondence");parbreak()
    }
    pair([Short title],m("short_title"))
  }
  let abstract-page()={
    let parts=(("abstract-introduction",[Introduction or background]),("abstract-sources",[Sources of data]),("abstract-agreement",[Areas of agreement]),("abstract-controversy",[Areas of controversy]),("abstract-growing",[Growing points]),("abstract-research",[Areas timely for developing research]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      s("abstract");parbreak()
      for (k,l) in parts{pair(l,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-part()={
    let keys=("introduction","sources-of-data","areas-of-agreement","areas-of-controversy","growing-points","areas-for-research","discussion","conclusions")
    let labels=([Introduction],[Sources of data],[Areas of agreement],[Areas of controversy],[Growing points],[Areas timely for developing research],[Discussion],[Conclusions])
    let body=s("body")
    let nodes=body.at("children",default:(body,))
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (lower(e.body.at("text",default:""))==lower(l.text) or (l==[Introduction] and e.body in ([Background],[Introduction or background])) or (l==[Sources of data] and e.body in ([Methods],[Methodology])) or (l==[Discussion] and e.body==[Discussion and conclusions]))))
    let done=()
    let emit(i)=sec(labels.at(i),s(keys.at(i)))
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e;s(keys.at(i));parbreak()
        if i==6 and e.body==[Discussion and conclusions] and idx.at(7)==none{s("conclusions");done.push(7)}
        done.push(i)
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let supplement()={
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    sec([Supplementary material],s("supplementary"));sec([Supplementary captions],s("supplementary-caption"))
    if has(s("appendix")){heading(numbering:none)[Appendix];counter(heading).update(0);set heading(numbering:"A.1");s("appendix")}
  }
  if mode=="supplement"{title();supplement();refs()}
  else{
    title-page()
    if has(s("abstract")) or has(s("body")) or ("abstract-introduction","abstract-sources","abstract-agreement","abstract-controversy","abstract-growing","abstract-research","introduction","sources-of-data","discussion","conclusions").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract-page()
    body-part()
    sec([Glossary],s("glossary"))
    if named{
      sec([Acknowledgements],s("acknowledgements"))
      sec([Author contributions],s("author-contributions"))
      sec([Biographical details],s("author-biography"))
    }
    sec([Funding],priv("funding"))
    sec([Conflict of interest],priv("competing-interests"))
    sec([Data availability statement],priv("data-availability"))
    sec([AI disclosure],priv("ai-disclosure"))
    refs()
    sec([Figures],s("figures"))
    sec([Tables],s("tables"))
    sec([Additional figure captions],s("figure-legends"))
    if mode=="complete"{supplement()}
    else if ("supplementary","supplementary-caption","appendix").any(k=>has(s(k))){[Supplementary material is provided separately.]}
  }
}
