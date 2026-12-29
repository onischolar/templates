#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let alt-required(values,title)={
    let cap=number-text(title)
    let missing(x)=x==none or x=="" or x==cap
    let a=values.filter(x=>not missing(x)).dedup()
    if a.len()>0{block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] #a.join("; ")])}
    if values.len()==0 or values.any(missing){block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] Add a description of this image for accessibility.])}
  }
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file
  let named=not meta.is_blind and mode in ("title","review-copy","cover","manuscript")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let shorten(t)={
    let out=""
    for w in t.split(" "){
      if out!="" and (out+" "+w).len()>50{break}
      out=if out==""{w}else{out+" "+w}
    }
    out
  }
  let running=if has(g("short_title")){g("short_title")}else{shorten(meta.title)}
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    grid(columns:(1fr,auto),gutter:12pt,align(right,upper(running)),str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let identity()={
    title()
    for a in authors{
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      block(strong(a.name))
      for x in (units.join("; "),a.at("address",default:""),a.at("email",default:"")){if has(x){block(x)}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Contact details","contact-details")
    sect("Author note","author-note")
    sect("Biographical statements","biography")
    sect("Acknowledgments","acknowledgements")
    sect("Funding","funding")
    sect("Conflicts of interest","conflicts")
    sect("Ethics approval","ethics")
    sect("Consent to participate","consent-participate")
    sect("Consent for publication","consent-publication")
    sect("Author contributions","author-contributions")
    sect("AI declaration","ai-declaration")
    sect("Data availability","data-availability")
  }
  let abstract()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      {set par(first-line-indent:0pt);s("abstract")}
      parbreak()
    }
    if available("public-significance"){
      heading(numbering:none)[Public Significance Statement]
      {set par(first-line-indent:0pt);s("public-significance")}
      parbreak()
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let note-counter=counter("manuscript-note")
  let collect-note(it)=context {
    note-counter.step()
    context {
      let i=note-counter.get().first()
      [#metadata((index:i,body:it.body,origin:it.location()))<manuscript-note>#link(label("note-"+str(i)),super(str(i)))]
    }
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>context {
    if not query(<manuscript-note>).any(x=>x.value.origin==e.note.location()){e}
  }
  let endnotes(include-manual:true)=context {
    let entries=query(<manuscript-note>).map(e=>e.value)
    if entries.len()>0 or (include-manual and available("notes")){
      pagebreak(weak:true)
      heading(numbering:none)[Endnotes]
      for e in entries{block(width:100%,[#metadata(none)#label("note-"+str(e.index))#super(str(e.index)) #e.body])}
      if include-manual and available("notes"){s("notes")}
    }
  }
  let fnum(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n)=label("display-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<deferred-display>).any(x=>x.value.origin==f.location()){
      let n=numbering(f.numbering,fnum(f))
      let name=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(f.kind,n),[#if name!=none{[#name ]}#n])
    }else{r}
  }
  let alt-list(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(alt-list).flatten()
  }
  let mark(f,extra:"",group:"body")=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=numbering(f.numbering,fnum(f))
    if extra==""{block(width:100%,above:12pt,below:12pt,align(center,link(dest(f.kind,n),[Insert #f.supplement #n about here])))}
    [#metadata((origin:f.location(),kind:f.kind,n:n,extra:extra,group:group,body:p.body,title:p.title,translated:p.translated,note:p.note,supplement:f.supplement,alt:alt-list(p.body)))<deferred-display>]
  }
  let deferred(k,group:"body")=context{
    let all=query(<deferred-display>).map(x=>x.value).filter(x=>x.kind==k and x.group==group)
    for x in all{
      pagebreak(weak:true)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      [#metadata(none)#dest(k,x.n)]
      if x.title!=none{
        block(width:100%,below:7pt,sticky:true,align(left,strong([#x.supplement #x.n])))
        block(width:100%,below:7pt,sticky:true,align(left,emph(x.title)))
      }
      if k==image{alt-required(x.alt,x.title)}
      counter(footnote).update(0)
      set footnote(numbering:"a")
      x.body
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(above:5pt,x.note)}
    }
    if group=="body"{
      let key=if k==table{"tables"}else{"figures"}
      if available(key){
        if all.any(x=>x.extra==key){
          show figure.where(kind:image):set figure(alt:"Figure supplied above.")
          show figure.where(kind:table):set figure(alt:"Table supplied above.")
          show figure.where(kind:image):_=>[]
          show figure.where(kind:table):_=>[]
          s(key)
        }else{pagebreak(weak:true);s(key)}
      }
    }
  }
  let appendix()={
    let body=s("appendix")
    if has(body){
      let pieces=if body.has("children"){body.children}else{(body,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,cuts.len())){
        pagebreak(weak:true)
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>numbering("A1",i+1,n))
          set math.equation(numbering:n=>[(#letter#n)])
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,align(center,[#strong[Appendix#if cuts.len()>1{[ #letter]}]#if cuts.len()>0 and has(h.body){linebreak();strong(h.body)}]))
          show footnote:collect-note
          show figure.where(kind:image):set figure(alt:"Figure supplied in the appendix.")
          show figure.where(kind:table):set figure(alt:"Table supplied in the appendix.")
          show figure.where(kind:image):f=>mark(f,group:letter)
          show figure.where(kind:table):f=>mark(f,group:letter)
          if cuts.len()==0{heading(level:1,[Appendix])}
          oni-run-in-headings(pieces.slice(start,stop).join())
        }
        deferred(table,group:letter)
        deferred(image,group:letter)
      }
    }
  }
  if mode=="title"{if named{identity()}else{title()};return}
  if mode=="supplement"{title();sect("Supplementary material","supplement");if available("supplement"){refs()};return}
  if mode=="cover"{if named{identity();s("cover-letter")}else{title()};return}
  if mode=="review-copy" and named{identity();pagebreak(weak:true)}
  if available("abstract") or meta.keywords_list.len()>0 or available("public-significance"){
    abstract()
    if available("body"){pagebreak(weak:true)}
  }
  {
    if available("body") or (not available("abstract") and meta.keywords_list.len()==0 and not available("public-significance")){title();if named and mode!="review-copy"{for a in authors{block(a.name);block(a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).join("; "))}}}
    {
      show footnote:collect-note
      show figure.where(kind:image):set figure(alt:"Figure supplied after the references.")
      show figure.where(kind:table):set figure(alt:"Table supplied after the references.")
      show figure.where(kind:image):mark
      show figure.where(kind:table):mark
      let body=s("body")
      let bits=if has(body) and body.has("children"){body.children}else{(body,)}
      let first=bits.find(x=>x!=none and x.func()==heading)
      show heading.where(level:1):it=>if first!=none and first.body in ([Introduction],[INTRODUCTION]) and it.body==first.body{[]}else{block(width:100%,above:24pt,below:15.6pt,sticky:true,align(left,strong(it.body)))}
      show heading.where(level:2):set text(style:"italic")
      show heading.where(level:3):set text(weight:"bold",style:"italic")
      show heading.where(level:4):it=>strong(emph([#it.body. ]))
      show heading.where(level:5):it=>strong(emph([#it.body. ]))
      oni-run-in-headings(body,levels:(4,5))
    }
    {
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
      show text:_=>[]
      show heading:_=>[]
      show footnote:_=>[]
      show figure.where(kind:image):set figure(alt:"Figure supplied after the references.")
      show figure.where(kind:table):set figure(alt:"Table supplied after the references.")
      {
        show figure.where(kind:image):f=>mark(f,extra:"tables")
        show figure.where(kind:table):f=>mark(f,extra:"tables")
        s("tables")
      }
      {
        show figure.where(kind:image):f=>mark(f,extra:"figures")
        show figure.where(kind:table):f=>mark(f,extra:"figures")
        s("figures")
      }
    }
    if not named or not available("data-availability"){sect("Data availability","data-availability-blind")}
    refs()
    endnotes()
    deferred(table)
    deferred(image)
    appendix()
    if mode=="review-copy"{sect("Supplementary material","supplement");if named{sect("Cover letter","cover-letter")}}
  }
  if mode=="manuscript" and available("supplement"){
    block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic","Supplementary material is not included in this main export."))
  }
}
