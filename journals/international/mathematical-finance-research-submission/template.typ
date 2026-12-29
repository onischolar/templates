#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let symbol-note(n)=("†","‡","§","¶").at(calc.rem(n - 1,4))*calc.floor((n - 1)/4+1)
  let separate-table-notes(draw)={
    counter(footnote).update(0)
    set footnote(numbering:symbol-note)
    draw
  }
  let table-notes(draw)=context{
    let owner=here()
    let tc=counter("mf-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let i=tc.get().first()
          let mark=symbol-note(i)
          [#metadata((owner:owner,mark:mark,body:f.body,origin:f.location()))<mf-table-note>#super(mark)]
        }
      }
      draw
    }
    context{
      let entries=query(<mf-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,[#super(e.mark) #e.body])}
    }
  }
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  show:oni-figures.with(layout:parts=>if parts.kind!=table or mode in ("figures","tables","legends"){oni-figure-layout(parts)}else{table-notes(oni-figure-layout(parts))})
  let placement=g("artwork_layout",d:"submission")
  let appendices-inline=false
  let figure-list=true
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
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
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
    section("contact-details",[Correspondence])
  }
  let private()=if named{
    if has(s("acknowledgements")) or has(s("funding")) or has(s("ai-declaration")){
      heading(numbering:none)[Acknowledgments]
      s("acknowledgements")
      if has(s("funding")){heading(level:2,numbering:none)[Funding statement];s("funding");parbreak()}
      section("ai-declaration",[AI use declaration])
    }
    section("author-contributions",[Author contributions (CRediT)])
    if has(s("conflicts")) or g("conflict_status")=="none"{
      heading(numbering:none)[Conflicts of interest]
      if has(s("conflicts")){s("conflicts")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
      parbreak()
    }
    section("ethics",[Ethics approval statement])
    if has(s("data-availability")){heading(numbering:none)[Data availability statement];s("data-availability");parbreak()}
  }
  let abstract()={
    let parts=(("abstract-introduction","Introduction"),("abstract-background","Background"),("abstract-objective","Objective"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusion","Conclusion"))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in parts {if has(s(k)){block(width:100%,[*#label:* #s(k)]);parbreak()}}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:lead,[*Keywords:* #meta.keywords_list.join("; ")])}
    section("practitioner-points",[Practitioner Points])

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
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let nc=counter("mf-endnote")
  show footnote.entry:f=>context if not query(<mf-endnote>).any(m=>m.value.origin==f.note.location()) and not query(<mf-table-note>).any(m=>m.value.origin==f.note.location()){f}
  let note-source(body)={
    show footnote:f=>context{
      nc.step()
      context{
        let i=nc.get().first()
        [#metadata((index:i,body:f.body,origin:f.location()))<mf-endnote>#link(label("mf-note-"+str(i)),super(str(i)))]
      }
    }
    body
  }
  let notes()=context{
    let entries=query(<mf-endnote>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Endnotes]
      set par(first-line-indent:0pt)
      for e in entries{block(width:100%,[#metadata(none)#label("mf-note-"+str(e.index))#super(str(e.index)) #e.body])}
      s("notes")
    }
  }
  let main-content()={if has(s("body")){note-source(oni-run-in-headings(s("body"),levels:(4,5)))};s("figures");s("tables")}
  let body-with-appendix()={main-content();if appendices-inline{appendix()}}
  let collect(content,images:true,tables:false,move:false,source-only:false)={
    show figure:f=>context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<wiley-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} #if f.kind==table and placement=="submission"{[follows the references.]}else{[supplied separately.]}]))}else{f}
      }
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<wiley-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table #if placement=="submission"{[follows the references.]}else{[supplied separately.]}]))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<wiley-source-note>])}
        pdf.artifact(content)
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    let items=query(<wiley-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table and x.n==none and x.caption==none{if mode=="tables"{separate-table-notes(x.body)}else{table-notes(x.body)}}
        else if kind==table{let f=figure(x.body,kind:kind,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt);if mode=="tables"{separate-table-notes(f)}else{table-notes(f)}}
        else{figure(x.body,kind:kind,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)}
      }else if kind==image and x.caption!=none{block(width:100%,below:lead,[#strong[Figure#if x.n!=none{[ #x.n]}.] #x.caption])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{section("figure-legends",[Additional figure legends])}
  }
  if mode=="title"{title();ident();private()}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:f=>context if not query(<wiley-source-note>).any(m=>m.value==f.note.location()) and not query(<mf-table-note>).any(m=>m.value.origin==f.note.location()){f}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect({s("body");s("figures");s("tables");appendix()},images:mode!="tables",tables:mode=="tables",source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supporting information]);title();note-source(s("supplement"));note-source(appendix());refs();notes()}
  else{
    title()
    ident()
    abstract()
    if mode=="complete"{
      collect({main-content();note-source(appendix())},move:false)
    }else if placement in ("submission","revision"){collect(body-with-appendix(),tables:true,move:true)}
    else if figure-list{collect(body-with-appendix(),move:false)}else{body-with-appendix()}
    if mode!="complete" and not appendices-inline and has(s("appendix")){block(width:100%,above:6pt,[Appendices are submitted as supporting information.])}
    if named{private()}else{
      section("conflicts-blind",[Conflicts of interest])
      section("ethics-blind",[Ethics approval statement])
      section("data-availability-blind",[Data availability statement])
      section("ai-declaration-blind",[AI use declaration])
    }
    refs()
    if mode!="complete" and placement=="submission"{art(table,display:true)}
    if figure-list or placement!="inline"{art(image)}else{section("figure-legends",[Additional figure legends])}
    if mode=="complete"{section("supplement",[Supporting information])}
    else if has(s("supplement")){block(width:100%,above:6pt,[Supporting information is submitted separately.])}
    notes()
  }
}
