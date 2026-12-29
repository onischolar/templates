#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let ident()=if named{
    set par(first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let all=authors.map(units).flatten().dedup()
    if authors.len()>0{
      block(width:100%,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",all.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join(", "))
      for (i,u) in all.enumerate(){block([#super(numbering("a",i+1)) #u])}
      for a in authors{
        if has(a.at("email",default:"")) or a.at("corresponding",default:false){block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}: #a.at("email",default:"")])}
        for v in (a.at("address",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(v){block(v)}}
      }
    }
    section("correspondence",[Correspondence])
  }
  let abstract()={
    section("abstract",[Executive Summary])
    if meta.keywords_list.len()>0{block(width:100%,above:8pt,below:lead,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let collect(c,mark:true)=if has(c){
    show figure:f=>context{
      if f.kind not in (image,table){return f}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<stsc-display>])
      if mark{block(width:100%,above:6pt,below:6pt,align(center,[Insert #f.supplement#if n!=none{[ #n]} here]))}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<stsc-display>
      #if mark{block(width:100%,above:6pt,below:6pt,align(center,[Insert table here]))}
    ])
    c
  }
  let artwork(kind-only:none,legends:false)=context{
    let items=query(<stsc-display>).map(m=>m.value)
    for kind in (if kind-only==none{(table,image)}else{(kind-only,)}){
      for x in items.filter(a=>a.kind==kind){
        if not legends{pagebreak(weak:true)}
        if kind==table{
          if x.n!=none or x.caption!=none {
            block(width:100%,sticky:true,below:6pt,[#strong[Table#if x.n!=none{[ #x.n]}.] #if x.caption!=none{x.caption}])
          }
          x.body
        }else if legends{block(width:100%,[#strong[Figure#if x.n!=none{[ #x.n]}.] #if x.caption!=none{x.caption}])}
        else{figure(x.body,kind:image,caption:x.caption,numbering:if x.n==none{none}else{_=>x.n},alt:x.alt)}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        if x.footnotes!=none and not legends{x.footnotes}
      }
    }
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
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        collect(pieces.slice(start,end).join())
      }
    }
  }
  let private()=if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("conflicts",[Conflicts of interest])
    section("author-contributions",[Author contributions])
  }
  let cover()=if named{
    title(t:[Cover letter])
    title()
    ident()
    s("cover-letter")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    for (k,t) in (("cover-domain",[Topic area]),("cover-fit",[Fit with Organizational Dynamics]),("cover-article-type",[Article type]),("cover-issue",[Managerial issue]),("cover-contribution",[Contribution to practice or policy]),("cover-engagement",[Practitioner engagement]),("cover-position",[Positioning relative to the journal])){section(k,t)}
  }
  let body-control()={
    for (k,t) in (("managerial-challenge",[Managerial challenge]),("evidence-base",[Current evidence base]),("findings",[Findings / insights]),("body",none),("framework",[Managerial playbook: framework]),("checklist",[Checklist]),("action-plan",[30–60–90 day plan]),("boundaries-risks",[Boundaries and risks]),("conclusion-agenda",[Conclusion and agenda])){
      if has(s(k)){if t!=none{heading(t)};collect(s(k))}
    }
    collect(s("figures"),mark:false)
    collect(s("tables"),mark:false)
    appendix()
  }
  if mode=="title"{title();ident();private()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{title(t:[Supplementary material]);title();s("supplement");section("supplement-caption",[Supplementary file captions]);refs()}
  else if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(body-control())
    }
    if mode=="captions"{section("figure-legends",[Additional figure captions])}
    artwork(kind-only:if mode=="tables"{table}else{image},legends:mode=="captions")
  }
  else{
    title()
    ident()
    if mode=="complete"{private()}
    abstract()
    body-control()
    if named and mode!="complete" and (has(s("acknowledgements")) or has(s("funding")) or has(s("conflicts")) or has(s("author-contributions"))){block([Author declarations and acknowledgments are supplied on the separate title page.])}
    section(if named{"data-availability"}else{"data-availability-blind"},[Data availability])
    section(if named{"ai-declaration"}else{"ai-declaration-blind"},[Declaration of generative AI use])
    if mode=="manuscript" and (has(s("supplement")) or has(s("supplement-caption"))){block([Supplementary material is supplied separately.])}
    refs()
    artwork()
    section("figure-legends",[Additional figure captions])
    if mode=="complete"{
      if has(s("supplement")) or has(s("supplement-caption")){pagebreak(weak:true);section("supplement",[Supplementary material]);section("supplement-caption",[Supplementary file captions])}
      if named and ("cover-letter","cover-domain","cover-fit","cover-article-type","cover-issue","cover-contribution","cover-engagement","cover-position").any(k=>has(s(k))){pagebreak(weak:true);cover()}
    }
  }
}
