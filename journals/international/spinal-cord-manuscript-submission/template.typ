#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:top+right)
  set par.line(numbering:if g("line_numbers",d:true) and mode in ("manuscript","complete"){"1"}else{none},numbering-scope:"document")
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)])
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  set footnote.entry(separator:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<sc-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<sc-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("sc-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("sc-table-symbol").step()
        context{
          let n=counter("sc-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<sc-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Note.] #general])}
    context for m in query(selector(<sc-table-symbol-note>).after(start).before(here())){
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
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    for (i,a) in authors.enumerate(){
        block([#a.name])
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){
        if has(v){block(v)}
      }
      if corr!=none and a==corr{block([Corresponding author])}
    }
    section("contact-details",[Correspondence])
    section("author-note",[Author note])
    section("equal-contribution",[Equal contribution])
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let title-details()=if named{section("trial-registration",[Trial registration])}
  let has-cover=has(s("cover-letter")) or has(s("previous-review"))
  let cover()=if named{title(t:[Cover letter]);s("cover-letter");section("previous-review",[Previous reviewer comments])}
  let declarations()={
    if named{section("acknowledgements",[Acknowledgements])}
    for (k,l) in (("data-availability",[Data availability statement]),("author-contributions",[Author contributions]),("funding",[Funding]),("ethics",[Ethical approval]),("conflicts",[Competing interests])){
      heading(numbering:none,l)
      if has(s(safe(k))){s(safe(k));parbreak()}else if named and k=="funding" and g("no_funding",d:false){[No financial assistance was received in support of this study.];parbreak()}else if named and k=="conflicts" and g("no_competing_interests",d:false){[The authors declare no competing interests.];parbreak()}
    }
    section(safe("consent"),[Consent]);section(safe("consent-publication"),[Consent for publication])
  }
  let abstract()={
    let kind=g("article_type",d:"Original Research")
    let parts=(([Study Design],s("abstract-study-design")),([Objectives],(s("abstract-background"),s("abstract-objectives")).filter(has).join([ ])),([Setting],s("abstract-setting")),([Methods],s("abstract-methods")),([Results],s("abstract-results")),([Conclusions],s("abstract-conclusions")),([Sponsorship],s("abstract-sponsorship")))
    let labels=if kind=="Protocol"{parts.slice(0,4)+(([Ethics and Dissemination],(s("abstract-ethics-dissemination"),s("abstract-results"),s("abstract-conclusions")).filter(has).join([ ])),parts.last())}else{parts}
    if has(s("abstract")) or labels.any(x=>has(x.last())){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (l,v) in labels{if has(v) or (kind in ("Original Research","Systematic Review","Protocol") and l!=[Sponsorship] and (l!=[Setting] or kind!="Systematic Review")){if kind in ("Narrative Review","Perspective","Correspondence"){v}else{[*#l:* #v]};parbreak()}}
    }
    if not named and has(s("trial-registration-blind")){block([Trial registration: #s("trial-registration-blind")])}
    if meta.keywords_list.len()>0{if mode=="complete"{block([Keywords: #meta.keywords_list.join("; ")])}else{block([Keywords are not collected by this journal; they remain in the complete manuscript.])}}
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
    section("abbreviations",[Abbreviations])
    let body=s("body")
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.depth<=2 and x.body in ([Methods],[Method],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).depth<=items.at(mi).depth)}
    for i in range(items.len()+1){
      if mi!=none and i==(if stop==none{items.len()}else{stop}) and has(s(safe("ai-declaration"))){heading(level:calc.min(3,items.at(mi).depth+1),numbering:none)[AI use];s(safe("ai-declaration"));parbreak()}
      if i < items.len(){items.at(i)}
    }
    if mi==none{section(safe("ai-declaration"),[AI use])}
    s("tables");s("figures")
  }
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<sc-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#text("--- separately submitted ")#f.supplement#if n!=none{[ #n]}#text(" ---")]))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none))<sc-art>]}
        #if tables and not source-only and not tail{block(width:100%,above:6pt,below:6pt,align(center,text("--- separately submitted table ---")))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<sc-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    set par.line(numbering:if not display and mode in ("manuscript","complete") and g("line_numbers",d:true){"1"}else{none},numbering-scope:"document")
    let items=query(<sc-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          align(left,table-body(x.body,general:x.note))
        }else{art-caption(image,x.n,x.caption);align(center,x.body)}
      }else if kind==image and x.caption!=none{art-caption(image,x.n,x.caption)}
      if x.translated!=none{block(x.translated)}
      if kind!=table and x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image and not display{section("figure-legends",[Additional figure legends])}
  }
  if mode=="title"{title();ident();title-details()}
  else if mode=="cover"{title();ident();cover()}
  else if mode=="graphical-abstract"{set page(width:9cm,height:5cm,margin:0pt,numbering:none);set align(center+horizon);show figure.where(kind:image):f=>f.body;s("graphical-abstract")}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>if mode=="tables"{none}else{e}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect({s("body");s("tables");s("figures")},images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supplemental Digital Content]);title();appendix();s("supplement");section("supplement-legends",[Supporting information legends]);refs()}
  else{
    title()
    if named{ident();title-details();if mode=="complete" and has-cover{pagebreak(weak:true);cover()};if (authors.len()>0 or has(s("contact-details")) or has(s("author-note"))) and (has(s("body")) or has(s("abstract"))){pagebreak(weak:true)}}
    abstract()
    collect(main-content(),images:true,tables:true,move:true,tail:false)
    if has(s("body")) or has(s("abstract")){declarations()}
    refs()
    if mode=="complete"{appendix()}else if has(s("appendix")){block([The appendix is supplied as online supplementary material.])}
    context if query(<sc-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:false)}
    context if mode=="complete" and query(<sc-art>).any(m=>m.value.kind==table){pagebreak(weak:true);art(table,display:true)}
    context if mode=="complete" and query(<sc-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:true)}
    context if not query(<sc-art>).any(m=>m.value.kind==image){section("figure-legends",[Additional figure legends])}
    if mode=="complete"{
      if has(s("graphical-abstract")){pagebreak(weak:true);section("graphical-abstract",[Graphical abstract])}
      section("supplement",[Supporting information])
      section("supplement-legends",[Supporting information legends])
    }else{
      if has(s("supplement")) or has(s("supplement-legends")){block([Supporting information is supplied separately.])}
      if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
      if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
    }
  }
}
