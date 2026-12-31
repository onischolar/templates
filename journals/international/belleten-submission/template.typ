#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:1cm,right:0pt))
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ethics","consent-participate","ai-declaration","transparency"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let graphics-separate=true
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","complete","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let turk=meta.lang_code=="tr"
  let loc(en,tr)=if turk{tr}else{en}
  set page(paper:"a4",margin:2.5cm,header:context{
    let n=counter(page).get().first()
    if n>1{
      set par(first-line-indent:0pt,justify:false,leading:1pt)
      let rt=if has(g("short_title")){g("short_title")}else{meta.title}
      let rn=if has(g("running_author")){g("running_author")}else{authors.map(a=>a.name).join(", ")}
      if calc.even(n){grid(columns:(auto,1fr,auto),text(size:8pt,str(n)),align(center,text(size:11pt,if named{rn}else{[]})),[])}
      else{grid(columns:(auto,1fr,auto),[],align(center,text(size:11pt,rt)),text(size:8pt,str(n)))}
    }
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.5pt,spacing:7.5pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set block(width:100%,above:6pt,below:6pt,sticky:true)
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:7.5pt)
  show quote.where(block:false):set text(style:"italic")
  show quote.where(block:true):q=>block(inset:(left:1cm),{set text(size:9.5pt);set par(first-line-indent:0pt,leading:2.5pt,spacing:8.5pt,justify:true);q.body;if q.attribution!=none{align(right,q.attribution)}})
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{set par(first-line-indent:0pt,leading:3.39pt,spacing:3.39pt,justify:false);c.supplement;[ ];if c.numbering!=none{context c.counter.display(c.numbering);[. ]};c.body}))
  set table(align:left+top,inset:3pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3.39pt,spacing:3.39pt)
  set footnote.entry(separator:none,gap:1.5pt,indent:.5cm)
  show footnote.entry:set text(size:8.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
  set math.equation(numbering:"(1)",number-align:right)
  let head(t)=heading(numbering:none,t)
  let sect(t,k)=if available(k){head(t);s(k);parbreak()}
  let title()={
    if has(meta.title){block(width:100%,below:12pt,align(center,text(size:12pt,meta.title)))}
    if has(g("title_other")){block(width:100%,below:12pt,align(center,text(size:12pt,g("title_other"))))}
  }
  let title-area()={
    title()
    if named and authors.len()>0{
      let foot-data={
        for a in authors{
          let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
          let ds=(units.join("; "),a.at("address",default:""),a.at("present_address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:"")).filter(has)
          [#a.name: #ds.join("; ")]
          parbreak()
        }
        s("author-note")
      }
      block(width:100%,below:12pt,align(center,text(size:11pt,[#authors.map(a=>a.name).join(", ")#footnote(numbering:n=>"*",foot-data)])))
    }
  }
  let abs()={
    if available("abstract"){head(loc([Abstract],[Öz]));s("abstract")}
    if meta.keywords_list.len()>0{block([#strong(loc([Keywords:],[Anahtar Kelimeler:])) #meta.keywords_list.join(", ")])}
    if available("abstract-other"){head(loc([Öz],[Abstract]));s("abstract-other")}
    if has(g("keywords_other")){block([#strong(loc([Anahtar Kelimeler:],[Keywords:])) #g("keywords_other")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true);head(loc([References],[Kaynaklar]))
    if available("bibliography"){render-bib(s("bibliography"),size:10.5pt,leading:1.5pt,entry-spacing:7.5pt,hanging-indent:.5cm)}else{s("bib_manual")}
  }
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",size:10pt,t))
  let appendix()=if available("appendix"){pagebreak(weak:true);head(loc([Appendix],[Ekler]));set par(leading:3.39pt,spacing:3.39pt);s("appendix")}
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(left,strong([\[Place Table #n here\]])))}
          else{block(width:100%,above:6pt,below:6pt,align(left,strong(if fr{[(Figure #n ici)]}else{[(Figure #n here)]})))}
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
  let deferred(kind,break-first:true,show-body:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if show-body and (break-first or i>0){pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:3.39pt,spacing:3.39pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:6pt,sticky:true,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,below:6pt,sticky:true,emph(r.title))}
      }
      if show-body{align(center,r.body)}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
      if kind==image and not show-body and has(r.alt){block([#label([Alt text:],[Texte alternatif :]) #r.alt])}
    }
  }
  if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({s("body");s("tables");s("figures");s("appendix")},source-only:true,tables:false,images:true)
    deferred(image,break-first:false);return
  }
  if mode=="supplement"{title();sect(loc("Supplementary material","Ek materyal"),"supplement");return}
  title-area();abs()
  if mode=="title"{return}
  counter(footnote).update(0)
  s("body");s("tables");s("figures")
  sect(loc("Ethics statement","Etik beyan"),"ethics")
  sect(loc("Informed consent","Bilgilendirilmiş onam"),"consent-participate")
  sect(loc("Data availability","Veri erişimi"),"data-availability")
  if named{
    sect(loc("Funding","Finansman"),"funding");sect(loc("Acknowledgments","Teşekkür"),"acknowledgements")
    sect(loc("Author contributions","Yazar katkıları"),"author-contributions");sect(loc("Conflicts of interest","Çıkar çatışması"),"conflicts")
  }
  sect(loc("AI disclosure","Yapay zekâ beyanı"),"ai-declaration")
  refs();appendix()
  if mode=="complete"{sect(loc("Supplementary material","Ek materyal"),"supplement")}
}
