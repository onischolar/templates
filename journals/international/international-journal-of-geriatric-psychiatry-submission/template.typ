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
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<ijgp-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<ijgp-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body)=context{
    let start=here()
    counter("ijgp-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("ijgp-table-symbol").step()
        context{
          let n=counter("ijgp-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<ijgp-table-symbol-note>]
        }
      }
      body
    }
    context for m in query(selector(<ijgp-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  show: if mode in ("tables","figures","legends"){it=>it}else{oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    if has(g("short_title")){block([*Running title:* #g("short_title")])}
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    for a in authors{
      block([*#a.name*#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("contact-details",[Correspondence])
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{
      if has(s("acknowledgements")) or has(s("funding")){
        heading(numbering:none)[Acknowledgments];s("acknowledgements")
        if has(s("funding")){block(width:100%,[*Funding:* #s("funding")])}
      }
      section("author-contributions",[Author contributions])
    }
    if has(s(safe("conflicts"))) or named and g("conflict_status")=="none"{
      heading(numbering:none)[Conflicts of interest]
      if has(s(safe("conflicts"))){s(safe("conflicts"))}else{[The authors declare no conflicts of interest.]}
    }
    section(safe("ethics"),[Ethics approval statement])
    section(safe("consent"),[Patient consent statement])
    section(safe("data-availability"),[Data availability statement])
    section(safe("permission"),[Permission to reproduce material])
    section(safe("ai-declaration"),[AI use disclosure])
  }
  let abstract()={
    let parts=(("abstract-objective","Objectives"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusion","Conclusions"))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))) or has(s(safe("trial-registration"))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in parts{if has(s(k)){block(width:100%,[*#label:* #s(k)]);parbreak()}}
      if has(s(safe("trial-registration"))){block(width:100%,[*Trial registration:* #s(safe("trial-registration"))])}
    }
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    section("key-points",[Key points])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix(first-new-page:true)=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      if i>0 or first-new-page{pagebreak(weak:true)}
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
  let main-content()={
    if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))}
    s("figures");s("tables")
  }
  let hidden-appendix()=if has(s("appendix")){
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,pagebreak,raw,quote,line,rect):none
    show figure:f=>pdf.artifact([])
    show table:t=>pdf.artifact([])
    show image:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijgp-source-note>])}
    set heading(bookmarked:false,outlined:false)
    appendix()
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if graphic-alt(f.body).filter(has).len()>0{graphic-alt(f.body).filter(has).join("; ")}else{f.at("alt",default:none)}))<ijgp-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} #if tail and f.kind==table{[appears after the references.]}else{[supplied separately.]}]))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<ijgp-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,if tail{[Table appears after the references.]}else{[Table supplied separately.]}))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijgp-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    let items=query(<ijgp-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          if x.caption!=none or x.n!=none{block(width:100%,below:4pt,sticky:true,[*Table#if x.n!=none{[ #x.n]}.* #x.caption])}
          align(left,table-body(x.body))
        }else if kind==table and x.n==none and x.caption==none{x.body}
        else{{set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:[Figure],alt:x.alt);oni-figure(x.body,kind:image,caption:x.caption)}}
      }else if kind==image and x.caption!=none{block(width:100%,below:lead,[#strong[Figure#if x.n!=none{[ #x.n]}.] #x.caption])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image{section("figure-legends",[Additional figure legends])}
  }
  if mode=="title"{title();ident();declarations();section(safe("trial-registration"),[Clinical trial registration])}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>if mode=="tables"{none}else{e}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect({s("body");s("figures");s("tables")},images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="appendix"{title();appendix(first-new-page:false);refs()}
  else if mode=="supplement"{title(t:[Supporting information]);title();s("supplement");section("supplement-legends",[Supporting information legends]);refs()}
  else{
    title();ident();abstract()
    if mode=="complete" or placement=="inline"{collect(main-content(),move:false)}
    else{collect(main-content(),tables:placement in ("separate-all","tail-tables"),move:true,tail:placement=="tail-tables")}
    declarations()
    if mode!="complete"{hidden-appendix()}
    refs()
    if mode!="complete" and placement=="tail-tables"{pagebreak(weak:true);art(table,display:true)}
    art(image)
    section("supplement-legends",[Supporting information legends])
    if mode=="complete"{
      appendix();section("supplement",[Supporting information]);if named{section("cover-letter",[Cover letter])}
    }else{
      if has(s("appendix")){block([Appendices are supplied separately.])}
      if has(s("supplement")){block([Supporting information is supplied separately.])}
    }
  }
}
