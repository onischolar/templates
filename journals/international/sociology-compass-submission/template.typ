#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let placement=g("artwork_layout",d:"inline")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")

  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<wiley-table-symbol-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("wiley-table-symbol")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let n=tc.get().first() - 1
          let mark=("†","‡","§","¶").at(calc.rem(n,4))*(calc.floor(n/4)+1)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<wiley-table-symbol-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<wiley-table-symbol-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    if has(g("short_title")){block([*Running title:* #g("short_title")])}
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    for a in authors{
      block([*#a.name*#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("contact-details",[Correspondence]);section("present-address",[Present address details]);section("author-note",[Author note])
  }
  let private()=if named{
    section("acknowledgements",[Acknowledgments]);section("funding",[Funding statement])
    section("author-contributions",[Author contributions (CRediT)])
    if has(s("conflicts")) or g("conflict_status")=="none" or mode=="title"{
      heading(numbering:none)[Conflicts of interest]
      if has(s("conflicts")){s("conflicts")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
      parbreak()
    }
    section("ethics",[Ethics approval statement])
    section("consent",[Patient consent statement])
    section("trial-registration",[Clinical trial registration])
    if has(s("data-availability")) or mode=="title"{heading(numbering:none)[Data availability statement];s("data-availability");parbreak()}
    section("permission",[Permission to reproduce material])
  }
  let abstract()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:lead,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #letter]}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):set align(center)
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let main-content()={
    let body=s("body")
    let key=if named{"ai-methods"}else{"ai-methods-blind"}
    let parts=if has(body){body.at("children",default:(body,))}else{()}
    let p=parts.position(h=>h.func()==heading and number-text(h.body).match(regex("(?i)^(methods?|methodology|materials and methods|research methods?)$"))!=none)
    if not has(s(key)){body}else if p==none{body;section(key,[Research methodology])}else{
      let d=parts.at(p).at("depth",default:1)
      let end=parts.slice(p+1).position(h=>h.func()==heading and h.at("depth",default:1)<=d)
      let stop=if end==none{parts.len()}else{p+1+end}
      parts.slice(0,stop).join();block([*AI use in research:* #s(key)]);parts.slice(stop).join()
    }
    s("figures");s("tables")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let collect(body, source-only:false, tables:false, images:true, move:false, tail:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let legend=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(a=>has(a) and (legend==none or a.replace(regex("[[:space:]]+")," ")!=number-text(legend).replace(regex("[[:space:]]+")," "))).dedup()
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{none}))<wiley-art>])
        if not source-only and move{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n#if legend!=none{[: #legend]}. Supplied separately.]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n is supplied separately; see its legend at the end of the manuscript.]))}
        }else if not source-only{f}
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<wiley-art>]}
        #if tables and not source-only and move{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table is supplied separately.\]]))}
      ])
      if source-only{
        set figure(alt:"Source element")
        show text:none
        show raw:none
        show image:none
        show quote:q=>q.body
        show line:none
        set heading(bookmarked:false)
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<wiley-source-note>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let art(kind,display:false)=context{
    let items=query(<wiley-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          if x.caption!=none or x.n!=none{block(width:100%,below:4pt,sticky:true,[*Table#if x.n!=none{[ #x.n]}.* #x.caption])}
          table-body(block(width:100%,breakable:true,x.body))
        }else if kind==table and x.n==none and x.caption==none{x.body}
        else{figure(x.body,kind:kind,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)}
      }else if kind==image and x.caption!=none{block(width:100%,below:lead,[#strong[Figure#if x.n!=none{[ #x.n]}.] #x.caption])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{section("figure-legends",[Additional figure legends])}
  }
  if mode=="title"{title();ident();private()}
  else if mode=="cover"{if named{title(t:[Cover letter]);title();ident();s("cover-letter")}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:f=>context if not query(<wiley-source-note>).any(m=>m.value==f.note.location()) and not query(<wiley-table-symbol-note>).any(m=>m.value.loc==f.note.location()){f}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect(main-content(),images:mode!="tables",tables:mode=="tables",source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supporting information]);title();s("supplement");appendix();refs()}
  else{
    if named{{set page(numbering:none);title();ident();private();counter(page).update(0)};pagebreak(weak:true)}
    title();abstract()
    if mode=="complete"{collect(main-content(),move:false)}
    else if placement=="separate-all"{collect(main-content(),tables:true,move:true)}
    else if placement=="separate-figures"{collect(main-content(),move:true)}
    else{collect(main-content(),move:false)}
    if not named{for (k,lab) in (("conflicts-blind","Conflicts of interest"),("ethics-blind","Ethics approval"),("data-availability-blind","Data availability")){section(k,lab)}}
    refs();art(image)
    if mode=="complete"{appendix();section("supplement",[Supporting information]);if named{section("cover-letter",[Cover letter])}}
    else if has(s("appendix")) or has(s("supplement")){block(width:100%,above:6pt,[Appendices and supporting information are supplied separately.])}
  }
}
