#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let placement=g("artwork_layout",d:"tail-tables")
  let appendices-inline=true
  let figure-list=true
  let symbol-notes=true
  let line-on=g("line_numbers",d:true) and mode in ("manuscript","complete")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:.5in,all:true),justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if line-on
  show selector(figure).or(table,raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<wiley-table-symbol-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("wiley-table-symbol")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let n=tc.get().first() - 1
          let mark=numbering("a",n+1)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<wiley-table-symbol-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<wiley-table-symbol-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show: if symbol-notes {oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})}else{oni-figures}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let all-units=authors.map(units).flatten().dedup()
    if authors.len()>0{block(width:100%,align(center,authors.map(a=>{let marks=units(a).map(u=>numbering("a",all-units.position(x=>x==u)+1));[#a.name#if marks.len()>0{super(marks.join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]}).join([, ])))}
    for (i,u) in all-units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in authors{
      let ds=("address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
      if ds.len()>0{block([#a.name: #ds.join("; ")])}
    }
    if has(g("correspondence_phone")){block([*Telephone:* #g("correspondence_phone")])}
    section("contact-details",[Correspondence])
  }
  let declarations()={
    if named{
      section("funding",[Funding])
      section("author-contributions",[CRediT authorship contribution statement])
      heading(numbering:none)[Declaration of competing interest]
      if has(s("conflicts")){s("conflicts")}else if g("conflict_status")=="none"{[The authors declare no competing interests.]};parbreak()
      section("ethics",[Ethics approval])
      section("consent",[Consent])
      section("trial-registration",[Registration])
      heading(numbering:none)[Data availability statement];s("data-availability");parbreak()
      section("ai-declaration",[Declaration of AI and AI-assisted technologies in the writing process])
      section("acknowledgements",[Acknowledgments])
    }else{
      section("conflicts-blind",[Declaration of competing interest])
      section("ethics-blind",[Ethics approval])
      section("data-availability-blind",[Data availability])
      section("ai-declaration-blind",[Declaration of AI and AI-assisted technologies in the writing process])
    }
  }
  let abstract()={
    let parts=(("abstract-background","Background"),("abstract-objective","Purpose"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusion","Conclusion"))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in parts{if has(s(k)){block(width:100%,[*#label:* #s(k)]);parbreak()}}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:lead,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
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
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let main-content(with-appendix:false)={if has(s("body")){{counter(heading).update(0);set heading(numbering:"1.1");s("body")}};s("figures");s("tables");if with-appendix and appendices-inline{appendix()}}
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    show figure:f=>context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<wiley-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement#if n!=none{[ #n]} #if tail and f.kind==table{[appears after the references.]}else{[supplied separately.]}]))}else{f}
      }
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<wiley-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,if tail{[Table appears after the references.]}else{[Table supplied separately.]}))}
      ])
      if source-only{
        set heading(bookmarked:false,outlined:false)
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<wiley-source-note>])}
        pdf.artifact(content)
      }else{content}
    }else{content}
  }
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let alts(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alts).flatten()+alts(c.at("body",default:none))}
  let altline(body,title)={let v=alts(body).filter(a=>a not in (none,"") and a!=plain(title)).dedup();block(width:100%,[*Alt text:* #if v.len()>0{v.join("; ")}else{[Not supplied.]}])}
  let art(kind,display:false,image-only:false)=context{
    let items=query(<wiley-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table and symbol-notes{
          if x.caption!=none or x.n!=none{block(width:100%,below:4pt,sticky:true,[*Table#if x.n!=none{[ #x.n]}.* #x.caption])}
          table-body(x.body)
        }else if kind==table and x.n==none and x.caption==none{x.body}
        else if image-only and kind==image{align(center,x.body)}
        else{figure(x.body,kind:kind,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)}
      }else if kind==image and x.caption!=none{block(width:100%,below:lead,[#strong[Figure#if x.n!=none{[ #x.n]}.] #x.caption])}
      if not image-only and kind==image{altline(x.body,x.caption)}
      if not image-only and x.translated!=none{block(x.translated)}
      if not image-only and x.note!=none{block(x.note)}
      if not image-only and x.footnotes!=none{x.footnotes}
    }
    if not image-only and kind==image{section("figure-legends",[Additional figure legends])}
  }
  let graphical()=if has(s("graphical-abstract")){
    show figure:f=>f.body
    align(center,s("graphical-abstract"))
  }
  if mode=="graphical-abstract"{title(t:[Graphical abstract]);graphical()}
  else if mode=="permissions"{title(t:[Permissions]);if named{s("permission");s("permissions")}}
  else if mode=="title"{title();ident()}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter");section("revision-response",[Response to reviewers])}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:f=>context if not query(<wiley-source-note>).any(m=>m.value==f.note.location()) and not query(<wiley-table-symbol-note>).any(m=>m.value.loc==f.note.location()){f}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect(main-content(with-appendix:true),images:mode!="tables",tables:mode=="tables",source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supporting information]);title();s("supplement");refs()}
  else{
    title();ident()
    abstract()
    if mode=="complete"{collect(main-content(with-appendix:true),move:false)}
    else{collect(main-content(with-appendix:true),tables:true,move:true,tail:true)}
    declarations()
    refs()
    if g("cofirst_refs",d:false){block(width:100%,[Author names in bold designate shared co-first authorship.])}
    if mode!="complete"{pagebreak(weak:true);art(table,display:true)}
    art(image)
    if mode!="complete" and placement=="tail-tables"{pagebreak(weak:true);art(image,display:true,image-only:true)}
    if mode=="complete"{
      section("supplement",[Supporting information])
      if named{section("permission",[Permission to reproduce material]);section("permissions",[Permissions]);section("revision-response",[Response to reviewers])}
      if has(s("graphical-abstract")){pagebreak(weak:true);title(t:[Graphical abstract]);graphical()}
      if named{section("cover-letter",[Cover letter])}
    }else{
      if has(s("supplement")){block(width:100%,[Supporting information is supplied separately.])}
      if named and (has(s("permissions")) or has(s("permission"))){block(width:100%,[Permissions are supplied separately.])}
      if has(s("graphical-abstract")){block(width:100%,[Graphical abstract is supplied separately.])}
      if named and (has(s("cover-letter")) or has(s("revision-response"))){block(width:100%,[Cover letter and reviewer response are supplied separately.])}
    }
  }
}
