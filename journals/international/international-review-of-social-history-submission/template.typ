#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:2em))
  show:oni-figures
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"working")
  let main-layout=mode in ("main","working")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=if g("line_spacing",d:"one-and-half")=="double"{15.6pt}else{8.7pt}
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:1em)
  set block(spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:13pt,weight:"regular")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:2):set block(below:0pt,sticky:true)
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:3):set block(inset:(left:1em),above:lead,below:0pt,sticky:true)
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(kind:image):c=>context align(left,[Figure #c.counter.display(c.numbering). #c.body])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:lead)
  show table:set par(leading:lead,first-line-indent:0pt,spacing:lead)
  set table(inset:(x:5pt,y:4pt))
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,first-line-indent:0pt)
  let sec(k,l,numbered:false)=if has(s(k)){if numbered{heading(level:1,l)}else{heading(level:1,numbering:none,outlined:false,l)};s(k);parbreak()}
  let title(ack:false)=if has(meta.title){
    block(width:100%,sticky:true,align(left,{
      set par(justify:false,first-line-indent:0pt)
      text(size:14pt,weight:"regular",meta.title)
      if ack and named and (has(s("acknowledgements")) or has(s("funding")) or has(s("ai-declaration"))){
        footnote(numbering:n=>"*", (s("acknowledgements"),s("funding"),s("ai-declaration")).filter(has).join(parbreak()))
      }
    }))
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      if has(a.name){block(width:100%,sticky:true,a.name)}
      for u in units(a){block(width:100%,u)}
      if has(a.at("email",default:"")){block(link("mailto:"+a.email,a.email))}
      if a.at("corresponding",default:false){block([Corresponding author: #a.name])}
      if has(a.at("address",default:"")) and a.address not in units(a){block([Correspondence address: #a.address])}
      if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
      if has(a.at("orcid",default:"")){let url=if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid};block([ORCID: #link(url)])}
      if has(a.at("note",default:"")){block([#a.name: #a.note])}
    }
    if has(g("correspondence")){block(g("correspondence"))}
    sec("author-note",[Author notes])
  }
  let front(ack:false)={title(ack:ack);identity()}
  let coi()=if named{
    heading(numbering:none)[Competing interests]
    if has(s("competing-interests")){s("competing-interests")}
    else if g("conflict_status",d:"unspecified")=="none"{[The author(s) declare none.]}
  }else{sec("competing-interests-blind",[Competing interests])}
  let refs-section()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[Reference checking list]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let art-source(content,main:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<irsh-fig>])
        if main{block(width:100%,text(if n==none{"<FIGURE>"}else{"<FIGURE "+str(n)+">"}))}
      }
    }
    show image:i=>{pdf.artifact([#metadata((n:none,body:i,title:none,note:none,translated:none,footnotes:[]))<irsh-fig>]);if main{block([Unnumbered illustration supplied separately.])}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:table):f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<irsh-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context{if not query(<irsh-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let captured(legends:false)=context{
    for (i,x) in query(<irsh-fig>).map(m=>m.value).enumerate(){
      if legends{
        if x.n!=none or x.title!=none{block(width:100%,[#if x.n!=none{[Figure #x.n. ]}#if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }else{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.n!=none or x.title!=none{block([#if x.n!=none{[Figure #x.n. ]}#if x.title!=none{x.title}])}
        if x.note!=none{block(x.note)}
      }
    }
  }
  let table-source(content,main:false)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<irsh-table>])
        if main{block(width:100%,text(if n==none{"<TABLE>"}else{"<TABLE "+str(n)+">"}))}
      }
    }
    show table:x=>pdf.artifact([#metadata((n:none,body:x,title:none,note:none,translated:none,footnotes:[]))<irsh-table>#if main{block([Unnumbered table is placed at the end of the article.])}])
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:image):f=>pdf.artifact([])
      show image:i=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<irsh-hidden-note>])}
      content
    }
  }
  let captured-tables()=context{
    for (i,x) in query(<irsh-table>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if x.n!=none or x.title!=none{block(width:100%,sticky:true,[#if x.n!=none{[Table #x.n. ]}#if x.title!=none{x.title}])}
      x.body
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let summary()={
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
    if has(s("epigraph")){block(width:100%,above:lead,below:lead,align(right,[“#s("epigraph")”]))}
  }
  let body()={
    let c=s("body")
    let pieces=if has(c){c.at("children",default:(c,))}else{()}
    if has(s("ai-methods")){
      let pos=pieces.position(x=>x.func()==heading and number-text(x.body).match(regex("(?i)^((research )?(methods?|methodology)( and .+)?|materials and methods)$"))!=none)
      if pos!=none{pieces.insert(pos + 1,parbreak()+s("ai-methods")+parbreak())}
      else{block([Methodological note: #s("ai-methods")])}
    }
    pieces.join()
    s("tables");s("figures")
  }
  let appendix(hidden:false)=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);context if hidden{pdf.artifact([#metadata(none)])}else{block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])}}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c
  }
  let supplemental()={title();identity();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");sec("supplementary",[Supplementary material]);sec("supplementary-captions",[Supplementary captions])}
  let statement(k,lab)=sec(if named{k}else{k+"-blind"},lab)
  if mode=="cover"{if named{front();sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Reviewer suggestions])};return}
  if mode=="title"{front(ack:true);summary();coi();if named{sec("author-contributions",[Author contributions])};return}
  if mode=="references"{refs-section();return}
  if mode=="supplement"{supplemental();if g("appendix_separate",d:false){appendix()};return}
  if mode in ("figures","captions","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    if mode=="tables"{table-source(summary());table-source(body());if not g("appendix_separate",d:false){table-source(appendix())};counter(footnote).update(0);captured-tables();return}
    art-source(summary());art-source(body());if not g("appendix_separate",d:false){art-source(appendix())}
    if mode=="captions"{heading(numbering:none)[Figure captions]}
    captured(legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    return
  }
  front(ack:true)
  coi()
  counter(footnote).update(0)
  let main-content(c)=if main-layout{art-source(table-source(c,main:true),main:true)}else{c}
  main-content(summary())
  counter(heading).update(0)
  main-content(body())
  if has(s("notes")){block([Additional note#footnote(s("notes"))])}
  if not named and has(s("ai-declaration-blind")){block([AI disclosure#footnote(s("ai-declaration-blind"))])}
  if main-layout and g("appendix_separate",d:false) and has(s("appendix")){
    block([Appendices are supplied as supplementary material.])
    {
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure:f=>pdf.artifact([])
      show table:f=>pdf.artifact([])
      show image:f=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<irsh-hidden-note>])}
      appendix(hidden:true)
    }
  }else{main-content(appendix())}
  if named{sec("author-contributions",[Author contributions])}
  statement("ethics",[Ethics]);statement("data-availability",[Data availability])
  if main-layout{
    if has(s("bib_manual")){
      if mode=="working"{heading(numbering:none)[Manual reference checking list (not part of the submission)];s("bib_manual")}
      else{heading(numbering:none)[Manually entered references];s("bib_manual")}
    }
    if has(s("supplementary")) or has(s("supplementary-captions")){block([Supplementary material is supplied separately.])}
    if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){block([The cover letter and reviewer information are supplied separately.])}
    context{
      if query(<irsh-fig>).len()>0 or has(s("figure-legends")){
        heading(numbering:none)[Figure captions]
        captured(legends:true)
        s("figure-legends")
      }
      if query(<irsh-table>).len()>0{pagebreak(weak:true);heading(numbering:none)[Tables];captured-tables()}
    }
  }else{
    sec("figure-legends",[Figure captions])
    if has(s("bibliography")) or has(s("bib_manual")){refs-section()}
    if has(s("supplementary")) or has(s("supplementary-captions")){pagebreak(weak:true);supplemental()}
    if named{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Reviewer suggestions])}
  }
}
