#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"bold",style:"normal")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>emph([#h.body. ])
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)])
  }
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  set footnote.entry(separator:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<jts-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<jts-source-note>).any(m=>m.value==e.note.location()) and not query(<jts-endnote>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("jts-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("jts-table-symbol").step()
        context{
          let n=counter("jts-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<jts-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Note.] #general])}
    context for m in query(selector(<jts-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  let art-caption(kind,n,t)={
    if n!=none{block(width:100%,sticky:true,strong([#if kind==table{[Table]}else{[Figure]} #n]))}
    if has(t){block(width:100%,sticky:true,emph(t))}
  }
  show: if mode in ("tables","figures","legends"){it=>it}else{oni-figures.with(layout:p=>context{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body,general:p.note)}else{p.body}
    if not p.above{p.captions}
    if p.kind!=table and p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  })}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    for a in authors{
      block([#a.name#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){
        if has(v){block(v)}
      }
      if corr!=none and a==corr{block([Corresponding author])}
    }
    section("contact-details",[Correspondence])
    section("author-note",[Author note])
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    section(safe("ethics"),[Ethical approval])
    section(safe("consent"),[Informed consent])
    if named{section("trial-registration",[Clinical trial registration]);section("consent-publication",[Consent to publish])}
    if has(s(safe("conflicts"))) or named and g("conflict_status")=="none"{
      heading(numbering:none)[Competing interests]
      if has(s(safe("conflicts"))){s(safe("conflicts"))}else{[The authors declare no competing interests.]}
    }
    if named{section("funding",[Funding]);section("author-contributions",[Author contributions])}
    section(safe("data-availability"),[Data availability statement])
    section(safe("ai-declaration"),[AI use disclosure])
    if named{section("acknowledgements",[Acknowledgements])}
  }
  let abstract()={
    let parts=(("abstract-objective",[Objective]),("abstract-methods",[Method]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or has(s("abstract-background")) or parts.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      for (k,label) in parts{
        let raw=if k=="abstract-objective"{(s("abstract"),s("abstract-background")).filter(has).join([ ])}else{none}
        if has(raw) or has(s(k)){block(width:100%)[*#label:* #if has(raw){raw;[ ]}#s(k)]}
      }
    }
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join("; ")])}
    section("clinical-significance",[Clinical or methodological significance of this article])
  }
  let as-endnote(f)=context{
    counter("jts-endnote").step()
    context{
      let n=counter("jts-endnote").get().first()
      [#metadata((n:n,loc:f.location(),body:f.body))<jts-endnote>#link(label("jts-note-"+str(n)),super(str(n)))]
    }
  }
  let notes()=context{
    let items=query(<jts-endnote>).map(m=>m.value)
    if items.len()>0{
      pagebreak(weak:true);heading(numbering:none)[Footnotes]
      for f in items{block(width:100%,above:lead,[#metadata(none)#label("jts-note-"+str(f.n))#super(str(f.n)) #f.body])};pagebreak(weak:true)
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix(first-new-page:true,hidden:false)=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      if not hidden and (i>0 or first-new-page){pagebreak(weak:true)}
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
        show heading.where(level:1):h=>if hidden{pdf.artifact([])}else{block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))}
        if cuts.len()==0{heading[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let main-content()={
    if has(s("body")){show footnote:as-endnote;oni-run-in-headings(s("body"),levels:(4,5))}
    s("tables");s("figures")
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
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if graphic-alt(f.body).filter(has).len()>0{graphic-alt(f.body).filter(has).join("; ")}else{f.at("alt",default:none)}))<jts-art>])
      if not source-only{
        if move{if not (tail and f.kind==table){block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} supplied separately.]))}}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<jts-art>]}
        #if tables and not source-only and not tail{block(width:100%,above:6pt,below:6pt,align(center,[Table supplied separately.]))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<jts-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    let items=query(<jts-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          align(left,table-body(x.body,general:x.note))
        }else if kind==table and x.n==none and x.caption==none{x.body}
        else{align(center,x.body);if x.n!=none{block(width:100%,strong([Figure #x.n]))}}
      }else if kind==image and x.caption!=none{art-caption(image,x.n,x.caption)}
      if (not display or kind==table) and x.translated!=none{block(x.translated)}
      if not display and kind!=table and x.note!=none{block(x.note)}
      if (not display or kind==table or mode=="figures") and x.footnotes!=none{x.footnotes}
    }
    if kind==image and not display{section("figure-legends",[Additional figure legends])}
  }
  let word-count()=if has(g("word_count")){block([Word count: #g("word_count")])}
  if mode=="title"{title();ident();word-count()}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode=="graphical-abstract"{title(t:[Graphical abstract]);s("graphical-abstract")}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>if mode=="tables"{none}else{e}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect({s("body");s("tables");s("figures")},images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supporting information]);title();s("supplement");section("supplement-legends",[Supporting information legends]);refs()}
  else{
    title()
    if named{ident()}
    word-count()
    if named and authors.len()>0 and (has(s("abstract")) or has(s("body")) or meta.keywords_list.len()>0){pagebreak(weak:true)}
    if ("abstract","abstract-objective","abstract-background","abstract-methods","abstract-results","abstract-conclusions","clinical-significance").any(k=>has(s(k))) or meta.keywords_list.len()>0{abstract()}
    collect(main-content(),images:true,tables:true,move:true,tail:false)
    declarations()
    refs()
    notes()
    appendix()
    if mode=="complete"{
      context if query(<jts-art>).any(m=>m.value.kind==table){pagebreak(weak:true);art(table,display:true)}
      context if query(<jts-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:true)}
      art(image)
      section("supplement",[Supporting information])
      section("supplement-legends",[Supporting information legends])
      section("graphical-abstract",[Graphical abstract])
      if named{section("cover-letter",[Cover letter])}
    }else{
      art(image)
      if has(s("supplement")) or has(s("supplement-legends")){block([Supporting information is supplied separately.])}
      if has(s("graphical-abstract")){block([The graphical abstract is supplied separately.])}
      if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
    }
  }
}
