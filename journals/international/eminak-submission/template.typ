#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics","consent-participate","ai-declaration","ai-methods","funding","conflicts"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","manuscript","author-details")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:30mm,right:20mm,top:20mm,bottom:20mm),header:context{
    set text(size:14pt)
    set par(first-line-indent:0pt,justify:false)
    align(right,str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:14pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:10.15pt,spacing:10.15pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:10.15pt,sticky:true,inset:0pt)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:10.15pt,justify:false)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  
  

  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:10.15pt,spacing:10.15pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table:set text(size:14pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:10.15pt,spacing:10.15pt)
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:14pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:10.15pt,spacing:10.15pt)
  set math.equation(numbering:"(1)",number-align:right)
  let head(t)=heading(numbering:none,t)
  let sect(t,k)=if available(k){head(t);s(k);parbreak()}
  let uk=meta.lang_code=="uk"
  let tr(en,ua)=if uk{ua}else{en}
  let title()={
    if has(g("udc")){block([#tr([UDC],[УДК]) #g("udc")])}
    if has(g("article_doi")){block([DOI: #g("article_doi")])}
    if has(meta.title){block(width:100%,below:10.15pt,sticky:true,align(center,strong(upper(meta.title))))}
  }
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",size:10pt,t))
  let titlepage()={
    title()
    if named{
      let aff(x)=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let units=authors.map(aff).flatten().dedup()
      block(width:100%,align(center,authors.map(x=>{
        [#x.name#if units.len()>1{super(aff(x).map(u=>numbering("1",units.position(y=>y==u)+1)).join(","))}]
      }).join([, ])))
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#if units.len()>1{super(numbering("1",i+1))} #u]))}
      for x in authors{
        let details=(("Postal address",x.at("address",default:"")),("Present address",x.at("present_address",default:"")),("Telephone",x.at("phone",default:"")),("Email",x.at("email",default:"")),("ORCID",x.at("orcid",default:"")))
        if details.any(z=>has(z.last())){
          block([#x.name: #details.filter(z=>has(z.last())).map(z=>[#z.first(): #z.last()]).join([; ])])
        }
      }
      sect("Author note","author-note")
      sect("Author contributions","author-contributions")
      sect("Competing interests","conflicts")
    }
  }

  let abs()={
    if available("abstract") or available("abstract-objective") or available("abstract-novelty") or available("abstract-conclusion"){
      head(tr([ABSTRACT],[АНОТАЦІЯ]));s("abstract")
      for (k,t) in (("abstract-objective",tr([The purpose of the research paper],[Мета дослідження])),("abstract-novelty",tr([The novelty of the research paper],[Наукова новизна])),("abstract-conclusion",tr([Conclusions],[Висновки]))){if available(k){parbreak();strong(t);[. ];s(k)}}
    }
    if meta.keywords_list.len()>0{block([#emph(tr([Keywords:],[Ключові слова:])) #meta.keywords_list.join(", ")])}
  }
  let refs()={
    let sources=g("source_keys",d:"").split(regex("\\s*,\\s*")).filter(has)
    let replaced=g("translated_reference_keys",d:"").split(regex("\\s*,\\s*")).filter(has)
    let entries=slots.at("bib_entries",default:())
    let works=entries.filter(e=>e.at("key",default:"") not in sources and e.at("key",default:"") not in replaced)
    let check=entries.filter(e=>e.at("key",default:"") in sources or e.at("key",default:"") in replaced)
    if works.len()>0 or available("bib_manual"){
      {show heading:set align(center);heading(numbering:none)[REFERENCES]};s("bib_manual");oni-bib-default(mode:"hanging",entries:works,hanging-indent:.5in,leading:10.15pt,entry-spacing:10.15pt)
    }
    if mode=="complete" and check.len()>0{head(tr([Source checking list],[Перелік джерел для перевірки]));oni-bib-default(mode:"hanging",entries:check,hanging-indent:.5in,leading:10.15pt,entry-spacing:10.15pt)}
  }
  let declarations()={
    sect("Ethics statement","ethics");sect("Informed consent","consent-participate")
    sect("Data availability","data-availability")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(left,{f.supplement;[ ];n;[. ];if p!=none{p.title}else if f.caption!=none{f.caption.body};linebreak();[\[Place table here\]]}))}
          else{block(width:100%,above:6pt,below:6pt,align(left,{f.supplement;[ ];n;[. ];if p!=none{p.title}else if f.caption!=none{f.caption.body};linebreak();[(Place figure here)]}))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(left,strong([\[Place table here\]])))}
      ])
      if source-only{
        show selector(text).or(raw,line,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
        show quote:q=>q.body
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let source-art(content)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let descriptions=graphic-alt(if p==none{f.body}else{p.body}).filter(has)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<submission-art>])
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
    content
  }
  show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and not query(<rrcs-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let start=here()
    counter("rrcs-table-note").update(0)
    {
      show footnote:f=>{
        counter("rrcs-table-note").step()
        context{
          let mark=numbering("a",counter("rrcs-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<rrcs-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<rrcs-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let deferred(kind,break-first:true,show-body:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if show-body and (break-first or i>0){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:10.15pt,spacing:10.15pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:10.15pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:10.15pt,sticky:true,emph(r.title))}
      }
      if show-body{if kind==table{table-body(r.body)}else{align(center,r.body)}}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
      if kind==image and not show-body and has(r.alt){block([Alt text: #r.alt])}
    }
  }

  let appendix(source-only:false)=if available("appendix"){
    if not source-only{pagebreak(weak:true);head([Appendix])}
    // Continuous Arabic figure/table numbers; appendix follows references.
    if source-only{capture(s("appendix"),source-only:true,tables:true,images:true)}else{capture(s("appendix"),tables:true,images:true)}
  }
  let details()=if named{sect("Author information","author-details-native");sect("Author information (English)","author-details-en")}
  if mode=="title"{titlepage();abs();details();return}
  if mode=="author-details"{titlepage();details();return}
  if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Source code","code");return}
  if mode in ("figures","legends"){
    set footnote.entry(separator:none);source-art({s("body");s("tables");s("figures");s("appendix")})
    if mode=="legends"{head(tr([Figure captions],[Підписи до рисунків]));s("figure-legends");deferred(image,break-first:false,show-body:false);sect("Image credits","image-credits")}
    else{deferred(image,break-first:false)}
    return
  }
  if named{titlepage()}else{title()}
  abs()
  if mode=="complete"{s("body");s("tables");s("figures")}else{capture({s("body");s("tables");s("figures")},tables:false,images:true)}
  if available("appendix"){head(tr([Appendix],[Додаток]));if mode=="complete"{s("appendix")}else{capture(s("appendix"),tables:false,images:true)}}
  declarations();sect("AI use in research methods","ai-methods");sect("AI use disclosure","ai-declaration")
  if named{sect("Acknowledgments","acknowledgements");sect("Funding","funding")}
  refs();sect("Additional figure captions","figure-legends");sect("Image credits","image-credits")
  if mode=="manuscript"{details()}
  if mode=="complete"{details();sect("Supplementary material","supplement");sect("Source code","code")}
}
