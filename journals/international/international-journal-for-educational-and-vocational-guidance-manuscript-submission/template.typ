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
  show heading.where(level:2):set text(weight:"bold",style:"normal")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):h=>[#emph(h.body). ]
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}]) #c.body])
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  set footnote.entry(separator:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<ijevg-table-symbol-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("ijevg-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("ijevg-table-symbol").step()
        context{
          let n=counter("ijevg-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<ijevg-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Note.] #general])}
    context for m in query(selector(<ijevg-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  show: oni-figures.with(layout:p=>context{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body,general:p.note)}else{p.body}
    if not p.above{p.captions}
    if p.kind!=table and p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  })
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    block(width:100%,align(center,authors.map(a=>a.name).join(", ")))
    for a in authors{
      for v in (a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup().join("; "),a.at("address",default:""),a.at("present_address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){if has(v){block(v)}}
    }
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    if corr!=none{block([Correspondence: #corr.name #corr.at("email",default:"")])}
    for (l,v) in (([Phone],g("correspondence_phone")),([Fax],g("correspondence_fax")),([Postal address],g("correspondence_address"))){if has(v){block([#l: #v])}}
    section("contact-details",[Correspondence]);section("author-note",[Author note]);section("prior-presentation",[Prior presentation])
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()=if named{
    section("acknowledgements",[Acknowledgments])
    heading(numbering:none)[Statements and Declarations]
    for (q,l) in (("funding",[Funding]),("conflicts",[Competing Interests]),("ethics",[Ethics approval]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("data-availability",[Data availability]),("materials-availability",[Materials availability]),("code-availability",[Code availability]),("author-contributions",[Author contributions])){
      let v=s(q)
      heading(numbering:none,level:2,l)
      if has(v){v}
      else if q=="funding" and g("no_funding",d:false){[The authors did not receive support from any organization for the submitted work.]}
      else if q=="conflicts" and g("no_competing_interests",d:false){[The authors have no relevant financial or non-financial interests to disclose.]}
      parbreak()
    }

  }
  let abstract()={
    let parts=("abstract","abstract-background","abstract-objectives","abstract-methods","abstract-results","abstract-conclusions").map(s).filter(has)
    if parts.len()>0{heading(numbering:none)[Abstract];parts.join([ ]);parbreak()}
    if has(s("trial-registration")){section("trial-registration",[Trial registration])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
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
  let main-content()={body-with-ai();s("tables");s("figures")}
  let supplement()={
    section("supplement",[Supplementary information])
    section("supplement-legends",[Supplementary captions])
  }
  if mode=="title"{title();ident();if has(g("word_count")){block([Word count: #g("word_count")])};declarations()}
  else if mode=="cover"{title();if named{ident();section("cover-letter",[Cover letter])}}
  else if mode=="supplement"{title();block([International Journal for Educational and Vocational Guidance]);ident();supplement();refs()}
  else{
    title()
    if named{ident();if has(g("word_count")){block([Word count: #g("word_count")])};declarations();if authors.len()>0 and (has(s("body")) or has(s("abstract"))){pagebreak(weak:true);title()}}
    abstract()
    oni-run-in-headings(main-content(),levels:(4,5))
    if not named{for (q,l) in (("funding-blind",[Funding]),("conflicts-blind",[Competing Interests]),("ethics-blind",[Ethics approval]),("consent-blind",[Consent to participate]),("data-availability-blind",[Data availability])){section(q,l)}}
    section("figure-legends",[Figure captions])
    refs()
    appendix()
    if mode=="complete"{supplement();if named{section("cover-letter",[Cover letter])}}
    else{
      if has(s("supplement")) or has(s("supplement-legends")){block([Supplementary information is supplied separately.])}
      if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
    }
  }
}
