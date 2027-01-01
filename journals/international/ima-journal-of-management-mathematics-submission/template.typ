#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], [ ], ())
  let mode = g("document_part", d: "main")
  let authors = if meta.is_blind {()} else {meta.authors}
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) {u.name_en} else {u.at("name", default: "")}).filter(has).dedup()
  let corresponding = authors.filter(a => a.at("corresponding", default: false))
  if corresponding.len()==0 {
    corresponding = authors.filter(a => has(a.at("email", default: ""))).slice(0, calc.min(1,authors.filter(a => has(a.at("email",default:""))).len()))
  }
  let symbols = ("†","‡","§","¶","‖","#")
  let sym(n) = symbols.at(calc.rem(n - 1,symbols.len())) + if n>symbols.len(){str(calc.floor((n - 1)/symbols.len())+1)}else{""}
  let section(k,title) = if has(s(k)) {
    heading(numbering: none,title)
    s(k)
  }
  let meaningful-alt(values,title)=values.filter(a=>a not in (none,"") and a.replace(regex("[[:space:]]+")," ")!=number-text(title).replace(regex("[[:space:]]+")," ")).dedup()
  let alt-text(c) = {
    if c==none {return ()}
    if c.func()==image {return if has(c.at("alt",default:none)){(c.alt,)}else{()}}
    let result=()
    for child in c.at("children",default:()) {result+=alt-text(child)}
    if c.has("body") {result+=alt-text(c.body)}
    result
  }
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let latex=g("page_format",d:"word")=="latex"
  let size=if latex{10pt}else{12pt}
  let baseline=if latex{12pt}else{17pt}
  let lead=baseline - size
  set page(paper:"a4",margin:if latex{(x:42mm,y:51mm)}else{(left:63pt,right:64.05pt,top:70.9pt,bottom:70.9pt)},numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:size,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:14.2pt,all:false))
  set heading(numbering:"1.1",supplement:[Section])
  show heading:set text(size:size,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:4)).or(heading.where(level:5)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:4)).or(heading.where(level:5)):set block(above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>{
    h
  }
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:2):set block(above:10pt,below:4pt,sticky:true)
  show heading.where(level:3):h=>context{
    if h.numbering==none{h}else{
      text(weight:"regular",style:"italic",[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body.])
      [ ]
    }
  }
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:8pt,below:8pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set text(size:size)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:it=>context{
    if it.kind in (table,image){
      [#upper(it.supplement)#if it.numbering!=none{[ #it.counter.display(it.numbering)]}. #if it.kind==table{emph(it.body)}else{it.body}]
    }else{it}
  }
  show figure.caption.where(position:top):set block(sticky:true)
  show:oni-figures.with(layout:p=>{
    if p.kind==table{p.words}
    if p.above {p.captions;v(4pt);p.body}else{p.body;v(4pt);p.captions}
    if p.kind==image {
      let alts=meaningful-alt(alt-text(p.body),p.title)
      if mode!="supplement" or alts.len()>0 {block(width:100%,above:3pt,align(left,[*Alt text:* #if alts.len()>0 {alts.join("; ")} else {[Please add a description of this figure for readers who cannot see it.]}]))}
    }
    if p.note!=none{block(above:3pt,p.note)}
    p.footnotes
  })
  set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(x:none,y:.45pt))
  show table:set text(size:size)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:if latex{8pt}else{10pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(clearance:9pt,gap:3pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,text(size:if latex{12pt}else{14pt},weight:"bold",meta.title)))}
  let front(include-abstract:true)={
    title()
    let groups=()
    for a in authors {
      let u=units(a)
      let address=a.at("address",default:"")
      let details=if has(address) and address not in u{u+(address,)}else{u}
      if groups.len()>0 and groups.last().details==details{
        let group=groups.pop()
        groups.push((details:details,unit-count:u.len(),authors:group.authors+(a,)))
      }else{groups.push((details:details,unit-count:u.len(),authors:(a,)))}
    }
    {
      set footnote(numbering:sym)
      for group in groups {
        block(width:100%,below:2pt,sticky:true,align(center,group.authors.map(a=>{
          smallcaps(a.name)
          if a in corresponding and has(a.at("email",default:"")){footnote([Corresponding author. Email: #a.email])}
          if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
          if has(a.at("note",default:"")){footnote(a.note)}
        }).join([ and ])))
        if group.details.len()>0{
          block(width:100%,below:8pt,align(center,emph({group.details.slice(0,group.unit-count).join([ and ]);if group.details.len()>group.unit-count{if group.unit-count>0{[, ]};group.details.last()}})))
        }
      }
      if not meta.is_blind and has(s("present-address")) {
        block(width:100%,below:5pt,align(center,[Present address#footnote(s("present-address"))]))
      }
    }
    if not meta.is_blind {
      for k in ("author-note","contact-details"){if has(s(k)){block(above:3pt,s(k))}}
    }
    counter(footnote).update(0)
    if not meta.is_blind and has(s("dedication")){block(width:100%,below:8pt,align(center,emph(s("dedication"))))}
    if include-abstract and has(s("abstract")){
      block(width:100%,inset:(x:14.2pt),below:8pt,{
        set text(size:size)
        set par(leading:lead,spacing:lead,first-line-indent:0pt)
        s("abstract")
        if meta.keywords_list.len()>0 {parbreak();[*Keywords:* #meta.keywords_list.join("; ").]}
      })
    }else if include-abstract and meta.keywords_list.len()>0{
      block(width:100%,inset:(x:14.2pt),below:8pt,text(size:size,[*Keywords:* #meta.keywords_list.join("; ").]))
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:36pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let lo=if i==0{0}else{starts.at(i)}
      let hi=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):h=>block(width:100%,above:11pt,below:6pt,sticky:true,strong([Appendix #letter#if h.body != [Appendix]{[. #h.body]}]))
        show figure.where(kind:image):set figure(numbering:n=>letter+str(n))
        show figure.where(kind:table):set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#letter.#n)])
        if starts.len()==0{heading(level:1)[Appendix]}
        oni-run-in-headings(pieces.slice(lo,hi).join(),levels:(3,))
      }
    }
  }
  let safe(k)=if meta.is_blind{k+"-blind"}else{k}
  let ai()={
    let b=s("body")
    let k=safe("ai-disclosure")
    let gk=safe("ai-declaration")
    if not has(s(k)) and not has(s(gk)){return b}
    let bits=if has(b){b.at("children",default:(b,))}else{()}
    let target=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Methodology],[Materials and Methods],[Materials and methods],[Data and Methods]))
    let stop=if target==none{none}else{range(target+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)<=bits.at(target).at("depth",default:1))}
    let disclosure()={heading(level:2,numbering:none)[Disclosure of AI use];s(k);s(gk);parbreak()}
    if stop==none{
      bits.join()
      disclosure()
    }else{bits.slice(0,stop).join();disclosure();bits.slice(stop).join()}
  }
  let funding-ack()={
    section(safe("funding"),[Funding])
    if not meta.is_blind{section("acknowledgements",[Acknowledgements])}
  }
  let declarations()={
    section(if meta.is_blind{"anonymous-competing-interests"}else{"competing-interests"},[Conflict of interest])
    section(safe("data-availability"),[Data availability])
    section(safe("ethics"),[Ethics approval])
    section(safe("consent-participate"),[Consent])
  }
  let cover()={
    section(safe("cover-letter"),[Cover letter])
    if not meta.is_blind{
      section("reviewer-suggestions",[Suggested reviewers])
      section("reviewer-conflicts",[Reviewer conflicts])
    }
    section(safe("ai-disclosure"),[AI disclosure])
    section(safe("ai-declaration"),[Additional AI disclosure])
  }
  let companion(include-bib:true)={
    title()
    block([IMA Journal of Management Mathematics — Electronic companion])
    if not meta.is_blind{
      for a in authors{block([#a.name #if has(a.at("email",default:"")){[; #a.email]}]);for unit in units(a){block(unit)}}
    }
    section("supplement",[Electronic companion])
    if include-bib{refs()}
  }
  if mode=="cover-letter"{front(include-abstract:false);cover();return}
  if mode=="title-page"{front(include-abstract:false);funding-ack();declarations();return}
  if mode=="supplement"{companion();return}
  front()
  oni-run-in-headings({ai();s("tables");s("figures")},levels:(3,))
  if has(s("managerial-implications")){heading(level:1)[Managerial Implications];s("managerial-implications")}
  funding-ack()
  declarations()
  appendix()
  refs()
  if mode=="preview"{
    if has(s("supplement")){pagebreak(weak:true);companion(include-bib:false)}
    if has(s(safe("cover-letter"))) or (not meta.is_blind and (has(s("reviewer-suggestions")) or has(s("reviewer-conflicts")))){pagebreak(weak:true);cover()}
  }else{
    if has(s("supplement")){block([Electronic companion is supplied separately.])}
    if has(s(safe("cover-letter"))) or (not meta.is_blind and (has(s("reviewer-suggestions")) or has(s("reviewer-conflicts")))){block([Cover letter and reviewer information are supplied separately.])}
  }
}
