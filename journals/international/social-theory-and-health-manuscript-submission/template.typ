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
  set page(paper:g("paper_size",d:"a4"),margin:1in,numbering:"1",number-align:top+right)
  set par.line(numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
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
  show footnote.entry:e=>context if not query(<sth-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<sth-source-note>).any(m=>m.value==e.note.location()) and not query(<sth-endnote>).any(m=>m.value.origin==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("sth-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("sth-table-symbol").step()
        context{
          let n=counter("sth-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<sth-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Note.] #general])}
    context for m in query(selector(<sth-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  let art-caption(kind,n,t)={
    if n!=none{block(width:100%,sticky:true,strong([#if kind==table{[Table]}else{[Fig.]} #n]))}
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
        block([#a.name#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){
        if has(v){block(v)}
      }
      if corr!=none and a==corr{block([Corresponding author])}
    }
    section("contact-details",[Correspondence])
    section("author-note",[Author note])
    if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
    if has(g("correspondence_address")){block([Postal address: #g("correspondence_address")])}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let title-details()=if named{section("author-biographies",[Author biographies])}
  let cover()=if named{title(t:[Cover letter]);s("cover-letter")}
  let has-cover=has(s("cover-letter"))
  let abstract()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let declarations()={
    if named{section("acknowledgements",[Acknowledgements])}
    for (k,l) in (("funding",[Funding]),("conflicts",[Competing interests]),("author-contributions",[Author contributions]),("ethics",[Ethics approval]),("consent",[Informed consent]),("consent-publication",[Consent for publication]),("data-availability",[Data availability]),("ai-declaration",[AI disclosure])){section(safe(k),l)}
  }
  let nc=counter("sth-endnote")
  let endnotes()=context{
    let notes=query(<sth-endnote>).map(m=>m.value)
    if notes.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      for n in notes{block(width:100%,[#metadata(none)#label("sth-endnote-"+str(n.index))#super(str(n.index)) #n.body])}
      s("notes")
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
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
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
    {
      show footnote:f=>context{nc.step();context{let n=nc.get().first();[#metadata((index:n,body:f.body,origin:f.location()))<sth-endnote>#link(label("sth-endnote-"+str(n)),super(str(n)))]}}
      s("body");appendix(first-new-page:false)
    }
    s("tables");s("figures")
  }
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<sth-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#text("--- insert ")#f.supplement#if n!=none{[ #n]}#text(" about here ---")]))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none))<sth-art>]}
        #if tables and not source-only and not tail{block(width:100%,above:6pt,below:6pt,align(center,text("--- insert table about here ---")))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<sth-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    set par.line(numbering:none)
    let items=query(<sth-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          align(left,table-body(x.body,general:x.note))
        }else{align(center,x.body);art-caption(image,x.n,x.caption)}
      }else if kind==image and x.caption!=none{art-caption(image,x.n,x.caption)}
      if x.translated!=none{block(x.translated)}
      if kind!=table and x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
    if kind==image and not display{section("figure-legends",[Additional figure legends])}
  }
  if mode=="title"{title();ident();title-details();if named and has-cover{pagebreak(weak:true);cover()}}
  else if mode=="cover"{title();ident();cover()}
  else if mode=="review-display"{collect(main-content(),images:true,tables:true,source-only:true);art(table,display:true);context if query(<sth-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:true)}}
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
    if named{ident()};title-details();if named and mode=="complete" and has-cover{pagebreak(weak:true);cover()};if (authors.len()>0 or has(s("contact-details")) or has(s("author-note"))) and (has(s("body")) or has(s("abstract"))){pagebreak(weak:true)}
    abstract()
    collect(main-content(),images:true,tables:true,move:true,tail:false)
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if has(g("manuscript_date")){block([Manuscript date: #g("manuscript_date")])}
    if has(s("body")) or has(s("abstract")){declarations()}
    endnotes();refs()
    context if query(<sth-art>).any(m=>m.value.kind==table){pagebreak(weak:true);art(table,display:true)}
    context if query(<sth-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:true)}
    section("figure-legends",[Additional figure legends])
    if mode=="complete"{
      section("supplement",[Supporting information])
      section("supplement-legends",[Supporting information legends])
    }else{
      if has(s("supplement")) or has(s("supplement-legends")){block([Supporting information is supplied separately.])}
      if named and has(s("cover-letter")){block([The cover letter is attached to the separate title-page document.])}
    }
  }
}
