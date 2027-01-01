#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=m("document_part",d:"main")
  let review=m("article_type",d:"article")=="book-review"
  let key(k)=if named{k}else{k+"-blind"}
  let venue="Theology and Science"
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=a in marked or (marked.len()==0 and fallback==a)
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:1em,justify:false)
  set heading(numbering:none)
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set block(above:31.2pt,below:15.6pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set heading(numbering:none)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  let nc=counter("theology-science-endnote")
  set footnote(numbering:"1")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let n=nc.get().first()
      [#metadata((n:n,body:f.body))<ts-note>#link(label("ts-note-"+str(n)),super(str(n)))]
    }
  }
  let endnotes()=context{
    let entries=query(<ts-note>).map(v=>v.value)
    if entries.len()>0 or present("notes") or present("endnotes"){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("ts-note-"+str(e.n))#e.n. #e.body])}
      s("notes");s("endnotes")
    }
  }
  let part(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let title()={
    if review{
      let fields=("book_author","book_title","book_city","book_publisher","book_year","book_pages","book_price","book_isbn").map(k=>m(k)).filter(has)
      if fields.len()>0{block(width:100%,below:12pt,strong(fields.join(", ")))}else{block(width:100%,below:12pt,strong(meta.title))}
      if fields.len()>0 and has(meta.title){block(width:100%,below:8pt,meta.title)}
    }else{block(width:100%,below:12pt,strong(meta.title))}
    if has(m("subtitle")){block(width:100%,below:6pt,m("subtitle"))}
  }
  let identity()=if named{
    set par(first-line-indent:0pt,leading:4pt)
    for a in people{block(width:100%,below:4pt,{
      strong(a.name);if corr(a){[ (Corresponding author)]};parbreak()
      for u in units(a){u;parbreak()}
      for k in ("department","location","address","email","orcid"){
        let v=a.at(k,default:"");if has(v){v;parbreak()}
      }
    })}
  }
  let abstract()={
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present){
      if review and mode!="complete"{block([Book reviews do not require an abstract; the abstract remains in the complete copy.])}
      else{block(width:100%,[*Abstract:*]);for k in ab{if present(k){s(k);parbreak()}}}
    }
    if meta.keywords_list.len()>0{if not review or mode=="complete"{block(width:100%,[*Key words:* #meta.keywords_list.join("; ")])}else{block([Book-review keywords remain in the complete copy.])}}
  }
  let refs()={
    let include-bib=(m("include_bibliography",d:false) or mode=="complete") and present("bibliography")
    if include-bib or present("bib_manual"){
      heading(numbering:none)[Bibliography]
      if include-bib{render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
    }
  }
  let body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Methodology],[Materials and Methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  },levels:(3,4,5))
  let appendix()=if present("appendix"){{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    s("appendix")
  }}
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let capture(content,source-only:false)={
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<ts-art>])
        if not source-only{block(align(center,[#f.supplement #if n!=none{n} is supplied separately; see its caption at the end.]))}
      }else if not source-only{f}
    }
    if source-only{
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none
      show footnote.entry:none
      pdf.artifact(content)
    }else{content}
  }
  let art(graphics:false)=context{
    let entries=query(<ts-art>).map(v=>v.value)
    if entries.len()>0 and not graphics{heading(numbering:none)[Figure captions]}
    for (i,r) in entries.enumerate(){
      if i>0 and graphics{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong([#r.supplement #r.n.]) #if r.title!=none{r.title}])}
      if graphics{r.body}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      r.footnotes
    }
  }
  let declarations()={
    if named{part("Acknowledgements","acknowledgements")}
    for (label,k) in (("Funding","funding"),("Author contributions","author-contributions"),("Competing interests","competing-interests"),("Ethics","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability")){
      part(label,key(k))
    }
    part("Author note",key("source-note"))
  }
  let supplement()={
    title();block(venue);identity();heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");part("Supplementary captions","supplementary-caption")
  }
  if mode=="cover"{title();identity();if named{part("Cover letter","cover-letter")};return}
  if mode=="supplement"{supplement();endnotes();refs();return}
  if mode in ("figures","captions"){
    capture({for k in ("body","figures","tables","appendix"){only-art(s(k))}},source-only:true)
    art(graphics:mode=="figures");part("Additional figure captions","figure-legends");endnotes();return
  }
  title();identity();abstract();part("List of symbols","symbols")
  let all()={body();s("figures");s("tables");appendix()}
  if mode=="complete"{all()}else{capture(all())}
  declarations();part("Table legends","table-legends")
  if mode!="complete"{art()}
  part("Additional figure captions","figure-legends")
  if mode=="complete" and present("supplement"){pagebreak(weak:true);supplement()}
  else if present("supplement"){block([Supplementary material is supplied separately.])}
  if mode!="complete" or not present("supplement"){part("Supplementary captions","supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{part("Cover letter","cover-letter")}else{block([The cover letter accompanies the submission separately.])}}
  endnotes();refs()
}
