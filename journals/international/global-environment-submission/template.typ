#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:2em))
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let main-layout=mode=="main"
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lead=15.6pt
  let fl=g("illustration_label",d:"Figure")
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB")
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:.5in)
  set block(spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>block(sticky:true,above:12pt,below:6pt,upper(h.body))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[#fl])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(kind:image):c=>context align(left,[ #fl #c.counter.display(c.numbering). #c.body])
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:lead)
  show table.cell:set par(leading:lead,first-line-indent:0pt,spacing:lead)
  set table(inset:(x:5pt,y:4pt))
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,first-line-indent:0pt)
  let sec(k,l,numbered:false)=if has(s(k)){if numbered{heading(level:1,l)}else{heading(level:1,numbering:none,outlined:false,l)};s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(left,{set par(justify:false);text(size:12pt,weight:"bold",meta.title)}))}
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
    if has(g("telephone")){block([Telephone: #g("telephone")])}
    sec("author-current-position",[Current positions]);sec("author-biographies",[Author biographies])
    sec("author-note",[Author notes])
  }
  let front()={title();identity()}
  let refs-section()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[Manually entered references]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let image-alts(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alts).flatten()+image-alts(c.at("body",default:none))}
  let alt-line(b,t)={
    let vals=image-alts(b).filter(x=>x not in (none,"") and x!=plain(t)).dedup()
    if vals.len()>0{block(width:100%,[*Alt text:* #vals.join("; ")])}
    else{block(width:100%,[*Alt text:* Not supplied.])}
  }
  let art-layout(p)={
    show image:i=>i
    {let captions={p.words;p.captions};let cg=if p.caption!=none or p.translated!=none{v(6pt,weak:false)}else{[]};if p.above{captions;cg;p.body}else{p.body;cg;captions};if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))};p.footnotes}
    if p.kind==image{alt-line(p.body,p.title)}else if not lower(plain(p.note)).contains("alt text:"){block([*Alt text:* Not supplied.])}
  }
  show image:i=>{
    i
    if mode in ("main","preview") and i.at("alt",default:none) in (none,""){block(width:100%,[*Alt text:* Not supplied.])}
  }
  show:oni-figures.with(layout:art-layout)
  let art-source(content,main:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<ge-fig>])
        if main{block(width:100%,[#if n!=none{[[Insert #fl #n here.]]}else{[[Insert illustration here.]]}]);alt-line(p.body,p.title)}
      }
    }
    show image:i=>{pdf.artifact([#metadata((n:none,body:i,title:none,note:none,translated:none,footnotes:[]))<ge-fig>]);if main{block([[Insert illustration here.]]);alt-line(i,none)}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      set math.equation(alt:"Equation")
      show math.equation:e=>pdf.artifact([])
      show selector(text).or(heading).or(ref).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:table):f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ge-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context{if not query(<ge-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let captured(legends:false)=context{
    for (i,x) in query(<ge-fig>).map(m=>m.value).enumerate(){
      if legends{
        if x.n!=none or x.title!=none{block(width:100%,[#if x.n!=none{[ #fl #x.n. ]}#if x.title!=none{x.title}])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        x.footnotes
        alt-line(x.body,x.title)
      }else{
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        if x.n!=none or x.title!=none{block(inset:(top:6pt),[#if x.n!=none{[ #fl #x.n. ]}#if x.title!=none{x.title}])}
        if x.note!=none{block(x.note)}
        if x.translated!=none{block(x.translated)}
        x.footnotes
      }
    }
  }
  let table-source(content,main:false)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<ge-table>])
        if main{block([#if n!=none{[[Insert Table #n here.]]}else{[[Insert table here.]]}]);if p.note!=none and lower(plain(p.note)).contains("alt text:"){block(p.note)}else{block([*Alt text:* Not supplied.])}}
      }
    }
    show table:x=>{pdf.artifact([#metadata((n:none,body:x,title:none,note:none,translated:none,footnotes:[]))<ge-table>]);if main{block([[Insert unnumbered table here.] Alt text: Not supplied.])}}
    if main{content}else{
      show heading:set heading(outlined:false,bookmarked:false)
      set math.equation(alt:"Equation")
      show math.equation:e=>pdf.artifact([])
      show selector(text).or(heading).or(ref).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show figure.where(kind:image):f=>pdf.artifact([])
      show image:i=>pdf.artifact([])
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ge-hidden-note>])}
      content
    }
  }
  let captured-tables(legends:false)=context{
    for (i,x) in query(<ge-table>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.n!=none or x.title!=none{block(width:100%,sticky:true,inset:(bottom:6pt),[#if x.n!=none{[Table #x.n. ]}#if x.title!=none{x.title}])}
      if not legends{x.body}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let summary()={
    sec("abstract",[ABSTRACT])
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let body()={if has(s("transliteration-note")){block([Transliteration note#footnote(s("transliteration-note"))])};s("body");s("tables");s("figures");s("illustrative-material")}
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);context block(width:100%,sticky:true,strong([Appendix #counter(heading).display("A"). #h.body]))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c
  }
  let supplemental()={title();identity();counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);set figure(numbering:"S1");sec("supplementary",[Supplementary material]);sec("supplementary-captions",[Supplementary captions])}
  let fields=(("ethics",[Ethical considerations]),("competing-interests",[Declaration of competing interests]),("funding",[Funding]),("data-availability",[Data availability]),("ai-declaration",[AI disclosure]))
  let ai-comment()={
    if g("ai_status")=="none"{block([AI-use declaration: No generative AI was used.])}
    if has(s("ai-declaration")){sec("ai-declaration",[AI-use declaration])}
    if g("ai_status")=="used" and not has(s("ai-declaration")){block([AI-use declaration: Details of use are required.])}
  }
  let declarations()={
    sec("funding",[Funding]);sec("acknowledgements",[ACKNOWLEDGEMENTS]);sec("author-contributions",[Author contributions])
    for (k,l) in fields{if k not in ("funding","ai-declaration"){sec(k,l)}};ai-comment()
  }
  let safe-statements()=for (k,l) in fields{if k!="ai-declaration"{sec(k+"-blind",l)}}
  if mode=="references"{refs-section();return}
  if mode=="cover"{if named{front();sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Reviewer suggestions]);ai-comment()}else{block([Identifying editor comments are omitted from the anonymous manuscript.])};return}
  if mode=="title"{front();if named{declarations()}else{safe-statements()};return}
  if mode=="supplement"{supplemental();return}
  if mode in ("figures","captions","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    if mode=="tables"{table-source(summary());table-source(body());table-source(appendix());counter(footnote).update(0);captured-tables();return}
    art-source(summary());art-source(body());art-source(appendix())
    if mode=="captions"{heading(numbering:none)[Illustration captions]}
    captured(legends:mode=="captions")
    if mode=="captions"{s("figure-legends");counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(heading).update(0);table-source(summary());table-source(body());table-source(appendix());heading(numbering:none)[Table captions];captured-tables(legends:true);s("table-legends")}
    return
  }
  front()
  let main-content(c)=if main-layout{art-source(table-source(c,main:true),main:true)}else{c}
  main-content(summary())
  if named and people.len()>0{pagebreak(weak:true)}
  counter(heading).update(0)
  main-content(body())
  if not named{safe-statements()}
  if has(s("notes")){block([Additional note#footnote(s("notes"))])}
  main-content(appendix())
  if named{if main-layout{sec("acknowledgements",[ACKNOWLEDGEMENTS]);sec("funding",[Funding]);sec("author-contributions",[Author contributions]);for (k,l) in fields{if k not in ("funding","ai-declaration"){sec(k,l)}}}else{declarations()}}
  if main-layout{
    context if query(<ge-table>).len()>0{pagebreak(weak:true);heading(numbering:none)[Tables];captured-tables()}
    context if query(<ge-fig>).len()>0{pagebreak(weak:true);heading(numbering:none)[Figures];captured()}
    sec("figure-legends",[Additional illustration captions]);sec("table-legends",[Additional table captions])
    if has(s("supplementary")) or has(s("supplementary-captions")){block([Supplementary material is supplied separately.])}
    if named and (has(s("ai-declaration")) or g("ai_status")!="unset"){block([AI-use declaration is supplied in the editor comments.])}
    if named and (has(s("cover-letter")) or has(s("reviewer-suggestions"))){block([The cover letter and reviewer information are supplied separately.])}
    if has(s("bib_manual")){heading(numbering:none)[Manually entered references];s("bib_manual")}
  }else{
    refs-section()
    sec("figure-legends",[Illustration captions]);sec("table-legends",[Table captions])
    if has(s("supplementary")) or has(s("supplementary-captions")){pagebreak(weak:true);supplemental()}
    if named{sec("cover-letter",[Cover letter]);sec("reviewer-suggestions",[Reviewer suggestions])}
  }
}
