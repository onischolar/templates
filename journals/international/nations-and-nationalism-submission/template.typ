#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set block(spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:lead+12pt,below:lead,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set block(above:lead+12pt,below:0pt,sticky:true)
  show heading.where(level:4):set text(weight:"bold",style:"italic")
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
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,{set par(justify:false);text(size:16pt,weight:"regular",meta.title)}))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let institutions=people.map(units).flatten().dedup()
  let marks(a)=units(a).map(u=>str(institutions.position(x=>x==u)+1)).join(",")
  let identity()=if named{
    if people.len()>0{
      block(width:100%,align(center,people.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}]).join(", ",last:" and ")))
      for (i,u) in institutions.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      for a in people{
        if has(a.at("address",default:"")) and a.address not in units(a){block([#a.name: #a.address])}
        if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
        if a.at("corresponding",default:false){block([#text("*")Correspondence: #a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}])}
        if not a.at("corresponding",default:false) and has(a.at("email",default:"")){block([#a.name: #a.email])}
        if has(a.at("orcid",default:"")){let url=if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid};block([#a.name: #link(url)])}
        if has(a.at("note",default:"")){block([#a.name: #a.note])}
      }
    }
    if has(g("correspondence")){block(g("correspondence"))}
    sec("author-note",[Author notes])
  }
  let authors-page()=if named{
    heading(numbering:none)[Author biographies]
    if has(s("author-biography")){s("author-biography")}
    if has(s("acknowledgements")) or has(s("funding")){heading(numbering:none)[Acknowledgements];if has(s("acknowledgements")){s("acknowledgements");parbreak()};if has(s("funding")){s("funding")}}
    sec("author-contributions",[Author contributions])
    sec("competing-interests",[Competing interests])
    block([Word count (including references and endnotes): #g("word_count")])
    heading(numbering:none)[AI declaration]
    if has(s("ai-declaration")){s("ai-declaration")}
    else if g("ai_status",d:"unspecified")=="none"{[The authors did not use generative AI or AI-assisted technologies.]} 
  }
  let front()={title();identity()}
  let refs-section()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(level:1)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let art-source(content,main:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<artp-fig>])
        if main{block(width:100%,align(center,if n==none{[Figure supplied separately.]}else{[Figure #n supplied separately.]}))}
      }
    }
    show image:i=>{pdf.artifact([#metadata((n:none,body:i,title:none,note:none,translated:none,footnotes:[]))<artp-fig>]);if main{block(align(center)[Unnumbered figure supplied separately.])}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:table):f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<artp-hidden-note>])}
      content
    }
  }
  let nc=counter("nn-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:f=>context{if not query(<nn-endnote>).any(m=>m.value.origin==f.note.location()) and not query(<artp-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let endnote(f)=context{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,body:f.body,origin:f.location()))<nn-endnote>#link(label("nn-note-"+str(n)),super(str(n)))]
    }
  }
  let print-notes(manual:true)=context{
    let entries=query(<nn-endnote>).map(m=>m.value)
    if entries.len()>0 or (manual and has(s("notes"))){
      heading(numbering:none)[Endnotes]
      for e in entries{block(width:100%,[#metadata(none)#label("nn-note-"+str(e.n))#super(str(e.n)) #e.body])}
      if manual and has(s("notes")){s("notes")}
    }
  }
  let captured(legends:false)=context{
    for (i,x) in query(<artp-fig>).map(m=>m.value).enumerate(){
      if legends{
        if x.n!=none or x.title!=none{block(width:100%,[#if x.n!=none{[Figure #x.n. ]}#if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
      }else{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
      }
    }
  }
  let summary()={
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let body()={s("body");s("tables");s("figures")}
  let appendix(hidden:false)=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);context if hidden{pdf.artifact([#metadata(none)])}else{block(width:100%,sticky:true,strong([Appendix #counter(heading).display("A"). #h.body]))}}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c
  }
  let supplemental()={title();identity();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");sec("supplementary",[Supplementary material]);sec("supplementary-captions",[Supplementary captions])}
  let statement(k,lab)=sec(if named{k}else{k+"-blind"},lab)
  if mode=="cover"{if named{front();sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Reviewer suggestions])};return}
  if mode=="title"{front();authors-page();return}
  if mode=="supplement"{
    {show footnote:endnote
      supplemental()
    }
    print-notes(manual:false)
    return
  }
  if mode=="appendix"{
    title()
    {show footnote:endnote
      appendix()
    }
    print-notes(manual:false)
    return
  }
  if mode in ("figures","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    art-source(summary());art-source(body())
    if mode=="captions"{heading(numbering:none)[Figure captions]}
    captured(legends:mode=="captions")
    if mode=="captions"{s("figure-legends")}
    return
  }
  front()
  {
    show footnote:endnote
    if mode=="main"{art-source(summary(),main:true)}else{summary()}
    counter(heading).update(0)
    if mode=="main"{art-source(body(),main:true)}else{body()}
    if mode=="main"{
      if has(s("appendix")){
        block([Appendices are supplied separately.])
        {
          show heading:set heading(outlined:false,bookmarked:false)
          show selector(text).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
          show figure:f=>pdf.artifact([])
          show table:f=>pdf.artifact([])
          show image:f=>pdf.artifact([])
          show footnote:f=>context{pdf.artifact([#metadata(f.location())<artp-hidden-note>])}
          appendix(hidden:true)
        }
      }
    }else{appendix()}
    if named{authors-page()}
    statement("ethics",[Ethics]);statement("data-availability",[Data availability]);if not named{statement("competing-interests",[Competing interests])}
    if mode=="main"{
      context {
        if query(<artp-fig>).len()>0 or has(s("figure-legends")){heading(numbering:none)[Figure legends];captured(legends:true);s("figure-legends")}
      }
      if has(s("supplementary")) or has(s("supplementary-captions")){block([Supporting information is supplied separately.])}
      if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){block([The cover letter and reviewer information are supplied separately.])}
    }else{
      sec("figure-legends",[Figure legends])
      if has(s("supplementary")) or has(s("supplementary-captions")){pagebreak(weak:true);supplemental()}
      if named{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Reviewer suggestions])}
    }
  }
  print-notes()
  refs-section()
}
