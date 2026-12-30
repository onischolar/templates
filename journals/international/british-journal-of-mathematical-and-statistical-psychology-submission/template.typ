#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let safe(k)=if named{s(k)}else{s(k+"-blind")}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6)):set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong(it.body).#h(.3em)]
  show heading.where(level:5):it=>[#strong(emph(it.body)).#h(.3em)]
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:3pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true):set block(above:7pt,below:7pt)
  show footnote.entry:e=>context if not query(<bjmsp-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<bjmsp-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("bjmsp-table-symbol")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let n=tc.get().first() - 1
          let mark=("†","‡","§","¶").at(calc.rem(n,4))*(calc.floor(n/4)+1)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<bjmsp-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<bjmsp-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,text(size:10pt,[#super(e.mark) #e.body]))
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let head(t,v)=if has(v){heading(numbering:none,t);v}
  let title()=block(above:0pt,below:10pt,align(center,text(size:12pt,weight:"bold",meta.title)))
  let ident()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block([#strong(a.name)#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("note",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    s("title-note");s("author-note");s("present-address")
  }
  let declarations()={
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none)[Acknowledgements]
      s("acknowledgements")
      if has(s("funding")){block([*Funding:* #s("funding")])}
    }
    let co=safe("competing-interests")
    if has(co){head([Conflict of interest],co)}else{head([Conflict of interest],safe("conflicts"))}
    heading(numbering:none)[Data and code availability statement]
    safe("data-availability");safe("code-availability")
    head([Ethics approval],safe("ethics"))
    head([Patient consent],safe("consent"))
    head([Clinical trial registration],safe("registration"))
    head([Permission to reproduce material],safe("permission"))
    heading(numbering:none)[Disclosure of the Use of Artificial Intelligence-Generated Content (AIGC) Tools]
    safe("ai-declaration")
    if named and (has(s("credit")) or has(s("author-contributions"))){head([CRediT author contributions],[#s("credit") #s("author-contributions")])}
  }
  let appendix()=if has(s("appendix")){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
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
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:8pt,sticky:true,strong([Appendix #letter. #h.body]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let content()={oni-run-in-headings(s("body"),levels:(4,5));s("tables");s("figures")}
  let collect(doc,images:true,tables:true,source-only:false)={
    show figure:f=>context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<bjmsp-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} supplied separately.]))}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<bjmsp-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table supplied separately.]))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<bjmsp-source-note>])}
        pdf.artifact(doc)
      }else{doc}
    }else{doc}
  }
  let art(kind,legends:false)=context{
    let items=query(<bjmsp-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if kind==table{
        if x.caption!=none or x.n!=none{block(width:100%,below:4pt,sticky:true,[*Table#if x.n!=none{[ #x.n]}.* #x.caption])}
        table-body(x.body)
      }else if legends{block([*Figure#if x.n!=none{[ #x.n]}.* #x.caption])}
      else{
        figure(x.body,kind:kind,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let abstract()={head([Abstract],s("abstract"));if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}}
  if mode=="title"{title();ident();if has(g("short_title")){block([*Short running title:* #g("short_title")])};abstract();if named{declarations()};return}
  if mode=="cover"{title();if named{s("cover-letter")};return}
  if mode=="supplement"{title();head([Supporting information],s("supplementary"));refs();return}
  if mode in ("tables","figures"){
    set footnote.entry(separator:none)
    heading(numbering:none,if mode=="tables"{[Tables]}else{[Figures]})
    collect({content();appendix()},images:mode=="figures",tables:mode=="tables",source-only:true)
    art(if mode=="tables"{table}else{image})
    return
  }
  title()
  ident()
  if named and has(g("short_title")){block([*Short running title:* #g("short_title")])}
  abstract()
  if mode=="revision"{collect(content())}else{content()}
  if named and mode=="complete"{declarations()}else if not named{
    if has(safe("data-availability")) or has(safe("code-availability")){head([Data and code availability statement],[#safe("data-availability") #safe("code-availability")])}
    head([Conflict of interest],safe("competing-interests"));head([Conflict of interest],safe("conflicts"));head([Ethics approval],safe("ethics"));head([Patient consent],safe("consent"));head([AI use disclosure],safe("ai-declaration"))
    head([Registration],safe("registration"));head([Permissions],safe("permission"))
  }
  if mode!="complete"{
    if has(s("supplementary")){block([Supporting information is supplied separately.])}
    if named and ("ai-declaration","data-availability","code-availability","acknowledgements","funding","credit","author-contributions","ethics","consent","registration","permission","competing-interests","conflicts").any(k=>has(s(k))){block([Author declarations are included in the separate title page.])}
    if named and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
  refs()
  if mode=="revision"{collect(appendix());context if query(<bjmsp-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure legends];art(image,legends:true)}}else{appendix()}
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);head([Supporting information],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);head([Cover letter],s("cover-letter"))}
  }
}
