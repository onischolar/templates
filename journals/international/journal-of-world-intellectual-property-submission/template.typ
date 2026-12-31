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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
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
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
    for a in authors{
      block([#a.name#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (units(a).join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("contact-details",[Correspondence])
    section("author-note",[Author note])
    section("present-address",[Present address details])
    section("biography",[About the author])
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let abstract()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join("; ")])}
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
    if items.len()>0 or has(s("notes")){
      pagebreak(weak:true);heading(numbering:none)[Endnotes]
      for f in items{block(width:100%,above:lead,[#metadata(none)#label("jts-note-"+str(f.n))#super(str(f.n)) #f.body])};s("notes")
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
    if has(s("body")){
      show footnote:as-endnote
      oni-run-in-headings(s("body"),levels:(4,5))
    }
    s("figures");s("tables")
  }
  let cover-page()={
    title();ident()
    block([Manuscript type: #if g("article_type",d:"article")=="note"{[Note]}else{[Original Article]}])
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if named{
      section("acknowledgements",[Acknowledgments]);section("funding",[Funding]);section("author-contributions",[Author contributions])
    }
  }
  let public-declarations()={
    if named and g("conflict_status")=="none" and not has(s("conflicts")){heading(numbering:none)[Conflict of interest];[The authors declare no conflicts of interest.]}else{section(safe("conflicts"),[Conflict of interest])}
    section(safe("ethics"),[Ethical approval])
    section(safe("data-availability"),[Data accessibility statement]);section(safe("ai-declaration"),[AI use disclosure])
  }
  if mode=="title"{cover-page()}
  else if mode=="cover"{title(t:[Cover letter]);cover-page();if named{s("cover-letter")}}
  else if mode=="supplement"{title(t:[Supporting information]);title();s("supplement")}
  else{
    if named and authors.len()>0{cover-page();pagebreak(weak:true)}
    title();abstract()
    main-content()
    {show footnote:as-endnote;appendix()}
    public-declarations()
    section("figure-legends",[Additional figure legends])
    refs();notes()
    if mode=="complete"{section("supplement",[Supporting information]);if named{section("cover-letter",[Cover letter])}}
    else if has(s("supplement")){block([Supporting information is supplied separately.])}
  }
}
