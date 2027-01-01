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
  let lead=3pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}]) #c.body])
  }
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set table(align:left+top,inset:(x:4pt,y:4pt))
  set footnote.entry(separator:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<bml-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<bml-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("bml-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("bml-table-symbol").step()
        context{
          let n=counter("bml-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<bml-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Note.] #general])}
    context for m in query(selector(<bml-table-symbol-note>).after(start).before(here())){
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
  let title(t:meta.title)=if has(t){if t==meta.title{block(g("article_type",d:"Original Article"))};block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name)).flatten().filter(has).dedup()
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    block(width:100%,align(center,authors.map(a=>{
      let marks=a.at("affiliation_list",default:()).map(u=>units.position(x=>x==u.name)).filter(x=>x!=none).map(x=>numbering("a",x+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}#if corr!=none and a==corr{super[\*]}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]
    }).join([, ])))
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in authors{for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){if has(v){block([#a.name: #v])}}}
    if corr!=none{block([Corresponding author: #corr.name #corr.at("email",default:"")])}
    for (l,v) in (([Telephone],g("correspondence_phone")),([Fax],g("correspondence_fax")),([Postal address],g("correspondence_address"))){if has(v){block([#l: #v])}}
    section("acknowledgements",[Acknowledgments]);section("contact-details",[Correspondence]);section("author-note",[Author note]);section("prior-presentation",[Prior presentation])
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    let fields=(("funding",[Funding]),("conflicts",[Competing interests]),("author-contributions",[Author contributions]),("ethics",[Ethics approval]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("data-availability",[Data availability]))
    if named or fields.any(x=>has(s(x.first()+"-blind"))){
      heading(numbering:none)[Statements and Declarations]
      for (k,label) in fields{
        let v=s(if named{k}else{k+"-blind"})
        if has(v){heading(level:2,numbering:none,label);v;parbreak()}
        else if k=="conflicts" and g("no_competing_interests",d:false){heading(level:2,numbering:none,label);[The authors have no relevant financial or non-financial interests to disclose.]}
      }
    }
  }
  let abstract()={
    let parts=((none,("abstract-background","abstract-objectives","abstract-methods","abstract-results","abstract-discussion","abstract-conclusions","abstract-case-presentation").map(s).filter(has).join([ ])),)
    if has(s("abstract")) or parts.any(x=>has(x.last())){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (l,v) in parts{if has(v){if l!=none{strong([#l: ])};v;parbreak()}}
    }
    if has(s("trial-registration")){block([*Trial registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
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
  let ai-label(x)={
    if x.func()==text{x.text}else if x.has("children"){x.children.map(ai-label).join("")}else if x.has("body"){ai-label(x.body)}else{""}
  }
  let body-with-ai()={
    let body=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if not has(s(key)){body;return}
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let hi=items.position(x=>x.func()==heading and ai-label(x.body).match(regex("(?i)\\b(methods?|methodology)\\b"))!=none)
    if hi==none{body;heading(numbering:none)[AI use];s(key);parbreak()}
    else{
      let depth=items.at(hi).at("depth",default:1)
      let stop=range(hi+1,items.len()).find(k=>items.at(k).func()==heading and items.at(k).at("depth",default:1)<=depth)
      if stop==none{stop=items.len()}
      items.slice(0,stop).join()
      heading(level:depth+1)[AI use];s(key);parbreak()
      items.slice(stop).join()
    }
  }
  let main-content()={
    body-with-ai()
    section("reporting-guidelines",[Reporting guidelines])
    s("tables");s("figures")
  }
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<bml-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#text("--- insert ")#f.supplement#if n!=none{[ #n]}#text(" about here ---")]))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none))<bml-art>]}
        #if tables and not source-only and not tail{block(width:100%,above:6pt,below:6pt,align(center,text("--- insert table about here ---")))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<bml-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    set par.line(numbering:none)
    let items=query(<bml-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          align(left,table-body(x.body,general:x.note))
        }else{align(center,x.body);if x.n!=none{block(width:100%,strong([Figure #x.n]))}}
      }else if kind==image and x.caption!=none{art-caption(image,x.n,x.caption)}
      if (not display or kind==table) and x.translated!=none{block(x.translated)}
      if not display and kind!=table and x.note!=none{block(x.note)}
      if (not display or kind==table or mode=="figures") and x.footnotes!=none{x.footnotes}
    }
    if kind==image and not display{section("figure-legends",[Additional figure legends])}
  }
  let title-disclosures()=if named{declarations()}
  if mode=="title"{title();ident()}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>if mode=="tables"{none}else{e}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect({s("body");s("tables");s("figures")},images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supplementary Information]);block([Bratislava Medical Journal]);title();ident();s("supplement");section("supplement-legends",[Supporting information legends]);refs()}
  else{
    title()
    if named{ident()}
    abstract()
    main-content()
    declarations()
    refs()
    appendix()
    section("reporting-checklist",[Reporting checklist])
    section("figure-legends",[Additional figure legends])
    
    if mode=="complete"{
      section("supplement",[Supporting information])
      section("supplement-legends",[Supporting information legends])
      if named{section("cover-letter",[Cover letter])}
    }else{
      if has(s("supplement")) or has(s("supplement-legends")){block([Supporting information is supplied separately.])}
      if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
    }
  }
}
