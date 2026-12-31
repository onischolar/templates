#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics","consent-participate","ai-declaration","ai-methods","funding","conflicts"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","manuscript","final")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  show quote.where(block:true):set text(style:"italic")
  show quote.where(block:true):set quote(quotes:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true,inset:0pt)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  
  

  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt)
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let head(t)=heading(numbering:none,t)
  let sect(t,k)=if available(k){head(t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(left,text(weight:"regular",meta.title)))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",size:10pt,t))
  let titlepage()={
    title()
    if named{
      let aff(x)=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let units=authors.map(aff).flatten().dedup()
      block(width:100%,align(center,authors.map(x=>{
        [#x.name#if units.len()>1{super(aff(x).map(u=>numbering("a",units.position(y=>y==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]
      }).join([, ])))
      for (i,u) in units.enumerate(){block(width:100%,align(center,[#if units.len()>1{super(numbering("a",i+1))} #u]))}
      for x in authors{
        let details=(("Postal address",x.at("address",default:"")),("Present address",x.at("present_address",default:"")),("Telephone",x.at("phone",default:"")),("Email",x.at("email",default:"")),("ORCID",x.at("orcid",default:"")))
        if x.at("corresponding",default:false) or details.any(z=>has(z.last())){
          block([#x.name#if x.at("corresponding",default:false){[ (Corresponding author)]}: #details.filter(z=>has(z.last())).map(z=>[#z.first(): #z.last()]).join([; ])])
        }
      }
      sect("Author note","author-note")
      sect("Author contributions","author-contributions")
      sect("Competing interests","conflicts")
    }
  }

  let abs()={
    if available("abstract-en"){head([Abstract]);s("abstract-en")}
    if available("abstract"){head([Abstract]);s("abstract")}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    head(if meta.lang_code=="de"{[Literatur]}else if meta.lang_code=="fr"{[Bibliographie]}else{[References]})
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}else{s("bib_manual")}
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
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:15.6pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:15.6pt,sticky:true,emph(r.title))}
      }
      if show-body{if kind==table{table-body(r.body)}else{align(center,r.body)}}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
      if kind==image and not show-body and has(r.alt){block([Alt text: #r.alt])}
    }
  }

  let bodyflow()=if available("body"){
    let b=s("body");let parts=if b.has("children"){b.children}else{(b,)}
    let first=parts.position(x=>x.func()==text and x.text.match(regex("[.!?]"))!=none)
    if available("abbreviation-system"){
      if first==none{b;footnote(s("abbreviation-system"))}
      else{
        let x=parts.at(first);let at=x.text.match(regex("[.!?]")).end
        parts.slice(0,first).join();text(x.text.slice(0,at));footnote(s("abbreviation-system"));text(x.text.slice(at));parts.slice(first+1).join()
      }
    }else{b}
  }
  if mode=="title"{titlepage();if named{sect("Funding","funding");sect("Acknowledgments","acknowledgements")};return}
  if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Source code","code");return}
  if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    source-art({s("body");s("tables");s("figures");s("appendix")})
    if mode=="legends"{head([Figure captions]);s("figure-legends");deferred(image,break-first:false,show-body:false);sect("Image credits","image-credits")}
    else{deferred(if mode=="tables"{table}else{image},break-first:false)}
    return
  }
  if named{titlepage()}else{title()}
  abs()
  if mode=="final"{capture({bodyflow();s("tables");s("figures")},tables:false,images:true)}else{bodyflow();s("tables");s("figures")}
  if available("appendix"){head([Appendix]);if mode=="final"{capture(s("appendix"),tables:false,images:true)}else{s("appendix")}}
  declarations();sect("AI use in research methods","ai-methods");sect("AI use disclosure","ai-declaration")
  if named{sect("Acknowledgments","acknowledgements");sect("Funding","funding")}
  if not named{sect("Funding","funding")}
  refs();sect("Additional figure captions","figure-legends");sect("Image credits","image-credits")
  if mode=="complete"{sect("Supplementary material","supplement");sect("Source code","code")}
}
