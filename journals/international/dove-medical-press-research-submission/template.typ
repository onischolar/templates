#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:3cm,numbering:"1",number-align:bottom+center)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("manuscript","complete")
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:16pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(size:14pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:13pt,weight:"bold")
  show heading.where(level:4):set text(size:12pt,style:"italic")
  show heading.where(level:5):set text(size:12pt,style:"italic")
  set figure(gap:8pt)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:(x:4pt,y:7.8pt),stroke:(top:.5pt,bottom:.5pt,left:none,right:none))
  show table:set par(first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  let notice(body)=block(width:100%,above:10pt,below:10pt,text(size:10pt,style:"italic",body))
  let title(note:none)=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let keys()=if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let author-block()=if named{
    let affs=authors.map(units).flatten().dedup()
    for a in authors{
      block(width:100%,sticky:true,[#a.name#super(units(a).map(u=>str(affs.position(v=>v==u)+1)).join(","))#if a.at("equal_contribution",default:false){super("*")}])
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
    if has(g("study_group")){block([On behalf of #g("study_group")])}
    for (i,u) in affs.enumerate(){block([#super(str(i+1))#u])}
    if authors.filter(a=>a.at("equal_contribution",default:false)).len()>1{block([#text("*") These authors contributed equally to this work])}
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      block([Correspondence: #a.name])
      for v in (a.at("address",default:""),a.at("phone",default:""),a.at("fax",default:""),a.at("email",default:"")){if has(v){block(v)}}
    }
    if has(g("correspondence_address")){block(g("correspondence_address"))}
    if has(g("correspondence_phone")){block([Tel: #g("correspondence_phone")])}
    if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
    sect("Contact details","contact-details");sect("Present address details","present-address");sect("Correspondence","correspondence")
    sect("Author note","author-note")
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let titlepage()={
    if has(g("article_type")){block(g("article_type"))}
    if named and has(g("running_author")){block([#g("running_author")#if authors.len()>1{[ et al]}])}
    title();author-block()
  }
  let abs-labs=((("abstract-background","abstract-objective"),[Purpose]),(("abstract-methods",),g("abstract_methods_label",d:"Methods")),(("abstract-results",),[Results]),(("abstract-discussion",),[Discussion]),(("abstract-conclusion","abstract-conclusions"),[Conclusion]))
  let abs()={
    if available("abstract") or abs-labs.any(x=>x.first().any(available)){
      block(width:100%,sticky:true,strong[Abstract:])
      if available("abstract"){s("abstract");parbreak()}
      for (ks,t) in abs-labs{
        let values=ks.map(s).filter(has)
        if values.len()>0{block(width:100%)[#strong[#t:] #values.join(parbreak())]}
      }
    }
    keys()
  }
  let paired(t,k,safe)={
    let v=if named and available(k){s(k)}else{s(safe)}
    if has(v){heading(numbering:none,t);v;parbreak()}
  }
  let statements()={
    sect("Abbreviations","abbreviations")
    paired("Ethics approval","ethics","ethics-blind")
    paired("Informed consent","consent-participate","consent-blind")
    if named{sect("Consent for publication","consent-publication")}
    paired("Data availability","data-availability","data-availability-blind")
    paired("Trial registration","trial-registration","trial-registration-blind")
    paired("Funding","funding","funding-blind")
    let v=(if named{("conflicts","competing-interests","conflict-of-interest")}else{("conflicts-blind","competing-interests-blind")}).map(s).filter(has)
    heading(numbering:none)[Disclosure]
    if v.len()>0{v.join(parbreak())}else if g("conflict_status")=="none"{[The authors report no conflicts of interest in this work.]}else{[Disclosure statement not provided.]}
    if named{sect("Author contributions","author-contributions");sect("CRediT","credit");sect("Collaborators","collaborators");sect("Acknowledgments","acknowledgements");sect("Author biography","author-biography");sect("Author disciplines","author-discipline");sect("Permissions","permissions");sect("Credits","credits")}
    let ai=if named and available("ai-declaration"){s("ai-declaration")}else{("ai-declaration-blind","anonymous-ai-declaration").map(s).filter(has).join(parbreak())}
    if has(ai){heading(numbering:none)[AI disclosure];ai}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:_=>none
  show footnote:f=>[ (#f.body)]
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n follows the references.]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n is supplied separately; legend follows the references.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — table appears after the references.\]]))}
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
        show image:none
        body
      }else{body}
    }else{body}
  }
  let legends()=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rows.len()>0 or available("figure-legends"){
      heading(numbering:none)[Figure legends]
      for r in rows{
        block(width:100%,above:10pt,[#strong[Figure #r.n:] #r.title#if has(r.title) and not number-text(r.title).ends-with("."){[.]}])
        if has(r.translated){r.translated}
        if has(r.note){block([*Notes:* #r.note])}
        r.footnotes
      }
      s("figure-legends")
    }
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if rows.len()>0 and kind==table and break-first{heading(numbering:none)[Tables]}
    for (i,r) in rows.enumerate(){
      if kind==image and (break-first or i>0){pagebreak(weak:true)}
      if r.n!=none and kind==table{block(width:100%,above:8pt,below:6pt,sticky:true,[#strong[Table #r.n] #r.title])}
      if kind==table{
        let nc=counter("dove-table-note")
        nc.update(0)
        {
          show footnote:f=>context{
            nc.step()
            context{let n=nc.get().first();[#metadata((table:i,index:n,body:f.body))<dove-table-note>#super(numbering("a",n))]}
          }
          r.body
        }
        context{for n in query(<dove-table-note>).map(x=>x.value).filter(n=>n.table==i){block(width:100%,[#super(numbering("a",n.index)) #n.body])}}
        if has(r.translated){block(r.translated)};if has(r.note){block([*Notes:* #r.note])};r.footnotes
      }else{
        r.body
        block(width:100%,[Figure #r.n])
      }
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
        pieces.slice(start,stop).join()
      }
    }
  }
  let body()={
    if available("introduction"){heading(numbering:none)[Introduction];s("introduction")}
    s("body")
    for (t,k) in (("Methods","methods"),("Results","results"),("Discussion","discussion"),("Conclusion","conclusion"),("Conclusions","conclusions")){
      if available(k){heading(numbering:none,t);s(k)}
    }
    s("tables");s("figures")
  }
  if mode=="title"{titlepage()}
  else if mode=="cover"{if named{title();author-block();sect("Cover letter","cover-letter")}}
  else if mode=="graphical"{
    set page(paper:"a4",margin:3cm,numbering:none)
    show figure.where(kind:image):f=>f.body
    block(width:100%,height:99mm,align(center,s("graphical-abstract")))
  }
  else if mode=="supplement"{title();sect("Supplementary material","supplement");sect("Supplementary material","supplementary");sect("Supplementary captions","supplementary-caption");if ("supplement","supplementary").any(available){refs()}}
  else if mode in ("tables","figures"){capture(body(),source-only:true);deferred(if mode=="tables"{table}else{image},break-first:false)}
  else{
    titlepage();abs();sect("Plain language summary","plain-language-summary")
    capture(body())
    statements()
    if available("notes"){sect("Notes","notes")}
    refs()
    deferred(table)
    legends()
    if mode=="complete"{deferred(image)}
    appendix()
    if mode=="complete"{
      sect("Graphical abstract","graphical-abstract")
      if ("supplement","supplementary","supplementary-caption").any(available){pagebreak(weak:true);sect("Supplementary material","supplement");sect("Supplementary material","supplementary");sect("Supplementary captions","supplementary-caption")}
      if named{sect("Cover letter","cover-letter")}
    }else{
      if available("graphical-abstract"){notice([The graphical abstract is supplied as a separate image.])}
      if ("supplement","supplementary","supplementary-caption").any(available){notice([Supplementary material is submitted separately.])}
      if named and available("cover-letter"){notice([The cover letter is supplied separately.])}
    }
  }
}
