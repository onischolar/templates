#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","manuscript","complete","cover")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  show heading.where(level:1):h=>if lower(plain(h.body))!="introduction"{block(width:100%,above:25.6pt,below:15.6pt,sticky:true,align(center,upper(h.body)))}
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title(note:none)=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,[#meta.title#note]))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let author-block()=if named{
    set par(first-line-indent:0pt)
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for v in (a.at("email",default:""),a.at("address",default:""),a.at("orcid",default:"")){if has(v){block(v)}}
      if a.at("corresponding",default:false){block([Corresponding author])}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
    sect("Present address details","present-address")
  }
  let private()=if named{

    for (t,k) in (("Author disciplines","author-discipline"),("Author biographies","author-biography"),("Author note","author-note"),("Contact details","contact-details"),("Correspondence","correspondence"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Permissions","permissions"),("Credits","credits")){sect(t,k)}

    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let data()={
    if not available("data-availability") and not available("data-availability-blind"){return}
    heading(numbering:none)[Data availability statement]
    if named and available("data-availability"){s("data-availability")}
    else if available("data-availability-blind"){s("data-availability-blind")}

  }
  let titlepage()={title();author-block();if named{sect("Contact details","contact-details");sect("Correspondence","correspondence");if has(g("word_count")){block([Word count: #g("word_count")])}}}
  let abs()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract")}
    keys()
  }
  let named-end()=if named{
    sect("Funding","funding")
    if available("acknowledgements"){block(width:100%,above:12pt,[Author's note: #s("acknowledgements")])}
    for (t,k) in (("Author disciplines","author-discipline"),("Author biographies","author-biography"),("Author note","author-note"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Permissions","permissions"),("Credits","credits")){sect(t,k)}
    if available("ai-declaration"){sect("AI disclosure","ai-declaration")}else{sect("AI disclosure","ai-declaration-blind");sect("AI disclosure","anonymous-ai-declaration")}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let flow(x)=if has(x){x}
  let endnote-counter=counter("submission-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote:f=>[ (#f.body)]
  show footnote.entry:_=>none
  let endnotes()=context{
    let entries=query(<submission-endnote>).map(e=>e.value)
    if entries.len()>0 or available("notes"){
      pagebreak(weak:true)
      heading(numbering:none)[Notes]
      for e in entries {block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
      if available("notes"){s("notes")}
    }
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
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Insert Table #n about here.]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n about here.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table is supplied at the end or in its separate file.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let legends(break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rows.len()>0 or available("figure-legends"){
      if break-first{pagebreak(weak:true)}
      heading(numbering:none)[Figure captions]
      for r in rows{
        block(width:100%,above:12pt,below:4pt,[FIGURE #r.n. #r.title])
        if has(r.translated){r.translated}
        if has(r.note){r.note}
        r.footnotes
        if not has(r.alt) or r.alt==number-text(r.title) or (r.alt=="Figure"){block([Alt text: A meaningful image description is needed.])}
        else{block([Alt text: #r.alt])}
      }
      s("figure-legends")
    }
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if r.n!=none{
        block(width:100%,above:0pt,below:8pt,sticky:true,[#upper(r.supplement) #r.n])
        if kind==table and has(r.title){block(width:100%,below:8pt,sticky:true,r.title)}
      }
      if kind==table{
        let note-counter=counter("publius-table-note")
        note-counter.update(0)
        {
          show footnote:f=>context{
            note-counter.step()
            context{let n=note-counter.get().first();[#metadata((table:i,index:n,body:f.body))<publius-table-note>#super(numbering("a",n))]}
          }
          r.body
        }
        context{for n in query(<publius-table-note>).map(x=>x.value).filter(n=>n.table==i){block(width:100%,[#super(numbering("a",n.index)) #n.body])}}
        if has(r.translated){block(r.translated)};if has(r.note){block(r.note)};r.footnotes
      }else{r.body}
    }
  }
  let appendix()=if available("appendix"){
    let body=s("appendix")
    let pieces=if body.has("children"){body.children}else{(body,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        show heading.where(level:1):h=>{
          block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,strong([Appendix#[ #letter]#if has(h.body) and h.body!=[Appendix]{linebreak();h.body}])))
        }
        if cuts.len()==0{heading(level:1,[Appendix])}
        flow(pieces.slice(start,stop).join())
      }
    }
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{title();sect("Cover letter","cover-letter");sect("Conflict of interest","conflicts");sect("Competing interests","competing-interests")}}
  else if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary material","supplementary");sect("Supplementary captions","supplementary-caption");if ("supplement","supplementary").any(available){refs()}}
  else if mode in ("figures","tables","captions"){
    capture({s("introduction");s("body");s("tables");s("figures")},source-only:true)
    if mode=="captions"{legends(break-first:false)}else{deferred(if mode=="tables"{table}else{image},break-first:false)}
  }else{
    titlepage();pagebreak(weak:true)
    abs()
    if available("body"){pagebreak(weak:true)}
    {
      show footnote:it=>context{
        endnote-counter.step()
        context{let i=endnote-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
      }
      capture({flow(s("introduction"));flow(s("body"));s("tables");s("figures")})
    }
    let c=("conclusion","conclusions").map(s).filter(has)
    if c.len()>0{heading(numbering:none)[Conclusions];c.join(parbreak())}
    data()
    if not named{sect("Ethics approval","ethics-blind");sect("Informed consent","consent-blind");sect("AI disclosure","anonymous-ai-declaration");sect("AI disclosure","ai-declaration-blind")}
    named-end()
    appendix()
    refs();endnotes()
    legends()
    if g("artwork_layout",d:"end")=="end" or mode=="complete"{deferred(table);deferred(image)}
    if mode=="complete"{
      if ("supplement","supplementary","supplementary-caption").any(available){pagebreak(weak:true);sect("Supplementary material","supplement");sect("Supplementary material","supplementary");sect("Supplementary captions","supplementary-caption")}
      if named{sect("Cover letter","cover-letter");sect("Conflict of interest","conflicts");sect("Competing interests","competing-interests")}
    }else{
      if ("supplement","supplementary","supplementary-caption").any(available){notice([Supplementary material is submitted separately.])}
      if named and ("cover-letter","conflicts","competing-interests").any(available){notice([The cover letter and conflict disclosures are supplied separately.])}
    }
  }
}
