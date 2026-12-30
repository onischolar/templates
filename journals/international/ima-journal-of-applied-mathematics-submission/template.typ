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
  let running-author = if has(g("running_authors")) and not meta.is_blind {g("running_authors")} else {""}
  let running-title = g("short_title")
  set document(title: meta.title, author: authors.map(a=>a.name), keywords:meta.keywords_list)
  set page(width:189mm,height:246mm,margin:(inside:33.5mm,outside:29.5mm,top:28mm,bottom:23mm),binding:left,
    header:context{
      let page-no=counter(page).get().first()
      if page-no>1 {
        let mark=if calc.odd(page-no){running-title}else{running-author}
        if calc.odd(page-no){
          grid(columns:(24pt,1fr,24pt),align:(left,center,right),[],text(size:8pt,upper(mark)),text(size:10pt,str(page-no)))
        }else{
          grid(columns:(24pt,1fr,24pt),align:(left,center,right),text(size:10pt,str(page-no)),text(size:8pt,upper(mark)),[])
        }
      }
    })
  set text(font:latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:(amount:15pt,all:false))
  set heading(numbering:"1.1.",supplement:[Section])
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:4)).or(heading.where(level:5)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:4)).or(heading.where(level:5)):set block(above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none {counter(math.equation).update(0)}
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
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
  show math.equation.where(block:true):set block(above:8pt,below:8pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show figure.caption:it=>context{
    if it.kind in (table,image){
      [#upper(it.supplement)#if it.numbering!=none{[ #it.counter.display(it.numbering)]}. #if it.kind==table{emph(it.body)}else{it.body}]
    }else{it}
  }
  show figure.caption.where(position:top):set block(sticky:true)
  show:oni-figures.with(layout:p=>{
    if p.kind in (image,table) and has(p.title) {
      pdf.artifact([#metadata((kind:p.kind,number:p.number,title:p.title)) <imamat-caption>])
    }
    if p.above {p.captions;v(4pt);p.body}else{p.body;v(4pt);p.captions}
    if p.kind==image {
      let alts=meaningful-alt(alt-text(p.body),p.title)
      if mode!="supplement" or alts.len()>0 {block(width:100%,above:3pt,align(left,[*Alt text:* #if alts.len()>0 {alts.join("; ")} else {[Please add a description of this figure for readers who cannot see it.]}]))}
    }
    if p.note!=none{block(above:3pt,p.note)}
    p.footnotes
  })
  set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(x:none,y:.45pt))
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set footnote.entry(clearance:9pt,gap:3pt)
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,text(size:12pt,weight:"bold",meta.title)))}
  let front()={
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
    if has(s("dedication")){block(width:100%,below:8pt,align(center,emph(s("dedication"))))}
    if has(s("abstract")){
      block(width:100%,inset:(x:18pt),below:8pt,{
        set text(size:9pt)
        set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
        s("abstract")
        if meta.keywords_list.len()>0 {parbreak();[*Keywords:* #meta.keywords_list.join("; ").]}
      })
    }else if meta.keywords_list.len()>0{
      block(width:100%,inset:(x:18pt),below:8pt,text(size:9pt,[*Keywords:* #meta.keywords_list.join("; ").]))
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[REFERENCES]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt)}else{s("bib_manual")}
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
  if mode=="cover-letter"{title();section("cover-letter",[Cover letter]);return}
  if mode=="supplement"{title();section("supplementary",[Supplementary material]);refs();return}
  front()
  oni-run-in-headings(s("body"),levels:(3,))
  section("funding",[Funding])
  if has(s("acknowledgements")) and not meta.is_blind{
    block(width:100%,above:8pt,[*Acknowledgements.* #s("acknowledgements")])
  }
  section(if not meta.is_blind{"competing-interests"}else{"anonymous-competing-interests"},[Conflict of interest])
  section(if meta.is_blind{"data-availability-blind"}else{"data-availability"},[Data availability])
  section(if meta.is_blind{"ai-disclosure-blind"}else{"ai-disclosure"},[Disclosure of AI use])
  refs()
  appendix()
  context {
    let caps=query(selector(<imamat-caption>).before(here())).map(x=>x.value)
    for (kind,title,prefix) in ((table,[List of table captions],[Table]),(image,[List of figure captions],[Fig.])) {
      let entries=caps.filter(x=>x.kind==kind)
      if entries.len()>0 {
        heading(numbering:none,title)
        for item in entries {
          block(above:4pt,text(size:9pt,[#if item.number!=none{[#item.number. ]}else{[#prefix. ]}#item.title]))
        }
      }
    }
  }
  for (k,h,part) in (("supplementary",[Supplementary material],"Supplementary material"),("cover-letter",[Cover letter],"Cover letter")){
    if has(s(k)){
      if mode=="preview"{pagebreak(weak:true);section(k,h)}else{
        block(width:100%,above:8pt,below:8pt,text(style:"italic",[#h is supplied separately.]))
      }
    }
  }
}
