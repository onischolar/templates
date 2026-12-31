#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let placement=g("artwork_layout",d:"inline")
  let appendices-inline=false
  let figure-list=true
  let early=true
  let symbol-notes=false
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
  show heading.where(level:1):set align(center)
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
  show: if symbol-notes {oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})}else{oni-figures}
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
    section("funding",[Funding statement])
    section("author-contributions",[Author contributions (CRediT)])
    heading(numbering:none)[Conflicts of interest]
    if has(s("conflicts")){s("conflicts")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
    parbreak()
    section("ethics",[Ethics approval statement])
    section("consent",[Patient consent statement])
    section("trial-registration",[Clinical trial registration])
    heading(numbering:none)[Data availability statement];s("data-availability");parbreak()
    section("permission",[Permission to reproduce material])
    section("preprint-reference",[Preprint reference])
  }
  let declarations()=if named{private()}else{
    section("conflicts-blind",[Conflicts of interest])
    section("ethics-blind",[Ethics approval statement])
    section("data-availability-blind",[Data availability statement])
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:lead,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let ack-end()=if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none)[Acknowledgments];s("acknowledgements");parbreak()
    if has(s("funding")){s("funding");parbreak()}
  }
  let aid()={
    let value=if named{if has(s("ai-disclosure")){s("ai-disclosure")}else{s("ai-declaration")}}else{if has(s("ai-disclosure-blind")){s("ai-disclosure-blind")}else{s("ai-declaration-blind")}}
    if has(value){heading(numbering:none)[Artificial Intelligence Disclosure (AID) Statement];value;parbreak()}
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
  let main-content(with-appendix:false)={if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))};s("figures");s("tables");if with-appendix and appendices-inline{appendix()}}
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    show figure:f=>context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<wiley-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} #if tail and f.kind==table{[appears after the references.]}else{[supplied separately.]}]))}else{f}
      }
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<wiley-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,if tail{[Table appears after the references.]}else{[Table supplied separately.]}))}
      ])
      if source-only{
        set heading(outlined:false,bookmarked:false)
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<wiley-source-note>])}
        pdf.artifact(content)
      }else{content}
    }else{content}
  }
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let alts(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alts).flatten()+alts(c.at("body",default:none))}
  let altline(body,title)={let v=alts(body).filter(a=>a not in (none,"") and a!=plain(title)).dedup();block(width:100%,[*Alt text:* #if v.len()>0{v.join("; ")}else{[Not supplied.]}])}
  let art(kind,display:false)=context{
    let items=query(<wiley-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table and symbol-notes{
          if x.caption!=none or x.n!=none{block(width:100%,below:4pt,sticky:true,[*Table#if x.n!=none{[ #x.n]}.* #x.caption])}
          table-body(x.body)
        }else if kind==table and x.n==none and x.caption==none{x.body}
        else{figure(x.body,kind:kind,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)}
      }else if kind==image and x.caption!=none{block(width:100%,below:lead,[#strong[Figure#if x.n!=none{[ #x.n]}.] #x.caption])}
      if kind==image{altline(x.body,x.caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{section("figure-legends",[Additional figure legends])}
  }
  let graphical()=if has(s("graphical-abstract")){
    show figure:f=>f.body
    align(center,s("graphical-abstract"))
  }
  if mode=="graphical-abstract"{title(t:[Graphical abstract]);graphical()}
  else if mode=="title"{title();ident();private()}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter");section("preprint-reference",[Preprint reference])}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:f=>context if not query(<wiley-source-note>).any(m=>m.value==f.note.location()) and (not symbol-notes or not query(<wiley-table-symbol-note>).any(m=>m.value.loc==f.note.location())){f}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect(main-content(with-appendix:true),images:mode!="tables",tables:mode=="tables",source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supporting information]);title();s("supplement");appendix();refs()}
  else{
    title();ident();declarations();pagebreak(weak:true)
    abstract()
    if mode=="complete"{collect(main-content(),move:false)}
    else if placement=="separate-all"{collect(main-content(),tables:true,move:true)}
    else{collect(main-content(),move:false)}
    ack-end()
    aid()
    refs()
    art(image)
    if mode=="complete"{
      appendix()
      section("supplement",[Supporting information])
      if has(s("graphical-abstract")){pagebreak(weak:true);title(t:[Graphical abstract]);graphical()}
      if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
    }else{
      if has(s("appendix")){block(width:100%,[Appendices are supplied separately.])}
      if has(s("supplement")){block(width:100%,[Supporting information is supplied separately.])}
      if has(s("graphical-abstract")){block(width:100%,[Graphical abstract is supplied separately.])}
      if named and has(s("cover-letter")){block(width:100%,[Cover letter supplied separately.])}
    }
  }
}
