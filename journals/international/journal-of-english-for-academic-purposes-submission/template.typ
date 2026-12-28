#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title","review-copy","conflicts","vitae","author-photos","cover-letter","manuscript")
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  let leading=15.6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading: set block(width:100%,above:21.6pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show figure.caption:set block(width:100%,below:4pt,sticky:true)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  set math.equation(numbering:"(1)")
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:(x:none,y:0.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:leading,spacing:leading)
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:leading,spacing:leading,first-line-indent:0pt)
  let field(k,v)=if has(v){block(width:100%,[#k: #v])}
  let front(t:title)=if has(t){block(width:100%,sticky:true,below:leading,align(center,strong(t)))}
  let section(label,k)=if has(s(k)){
    heading(numbering:none,label)
    s(k)
    parbreak()
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let authors-block()={
    if authors.len()>0{
      block(width:100%,sticky:true,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",affiliations.position(v=>v==u)+1)).join(","))}
        #if a.at("corresponding",default:false){super("*")}
        #if has(a.at("note",default:"")){footnote(a.note)}
      ]).join([, ]))
      for (i,u) in affiliations.enumerate(){block([#super(numbering("a",i+1)) #u])}
      for a in authors {
        if a.at("corresponding",default:false){
          block([#super("*") Corresponding author: #a.name])
          field("Address",a.at("address",default:""))
          field("Email",a.at("email",default:""))
        }
      }
    }
    s("contact-details")
  }
  let declarations()={
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Declaration of competing interests","conflicts")
    section("CRediT authorship contribution statement","author-contributions")
    section("Ethical approval","ethics")
    section("Data availability","data-availability")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){
      render-bib(s("bibliography"),size:12pt,leading:leading,entry-spacing:leading,hanging-indent:0.5in)
    }else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context{
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let an(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:an)
    set math.equation(numbering:n=>[(#an(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))){
      heading[Appendix]
    }
    contents
  }
  let record(f,export:false)=context{
    let p=oni-parts(f)
    if p!=none{
      let n=counter(figure.where(kind:image)).at(f.location()).first()
      let displayed=numbering(f.numbering,n)
      [#metadata((n:displayed,body:p.body,title:p.title,translated:p.translated,note:p.note))<ihe-image>]
      if not export{
        block(width:100%,above:6pt,below:6pt,[#f.supplement #displayed#if p.title!=none{[. #p.title]} — original artwork is in the Figures export.])
        if p.translated!=none{block(p.translated)}
        if p.note!=none{block(p.note)}
      }
    }
  }
  let figure-notes=counter("ihe-note")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode=="figures"
  show footnote.entry:f=>if mode=="figures"{[]}else{f}
  let figures()={
    {
      set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
      show text:_=>[]
      show selector(raw).or(quote).or(line).or(rect):none
      show heading:_=>[]
      show math.equation:_=>[]
      show footnote:_=>[]
      show footnote.entry:_=>[]
      show ref:_=>[]
      show table:_=>[]
      show figure.where(kind:table):_=>[]
      show figure.where(kind:image):f=>record(f,export:true)
      pdf.artifact({
        s("body")
        s("tables")
        s("figures")
        appendix()
      })
    }
    context {
      for (i,x) in query(<ihe-image>).map(v=>v.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        {
          figure-notes.update(0)
          show footnote:f=>context {
            figure-notes.step()
            context{
              let n=figure-notes.get().first()
              [#metadata((key:x.n,n:n,body:f.body))<ihe-note-text>#super(str(n))]
            }
          }
          x.body
        }
        if x.title!=none{block(width:100%,[Fig. #x.n. #x.title])}
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
        for n in query(<ihe-note-text>).map(v=>v.value).filter(v=>v.key==x.n){block([#super(str(n.n)) #n.body])}
      }
    }
    {
      show figure:_=>[]
      show table:_=>[]
      show selector(par).or(heading).or(raw).or(quote).or(math.equation).or(list).or(enum).or(line).or(rect):p=>context{
        [#metadata(p)<figure-slot-par>]
      }
      pdf.artifact(s("figures"))
    }
    context{
      for r in query(<figure-slot-par>){r.value}
    }
  }
  let notice(t)=block(width:100%,above:leading,below:leading,emph(t))
  if mode=="title"{
    front()
    if named{authors-block();declarations()}
  }else if mode=="conflicts"{
    front(t:[Declaration of competing interests])
    if named{s("conflicts")}
  }else if mode=="figures"{
    front(t:[Figures])
    figures()
  }else if mode=="highlights"{
    front(t:[Highlights])
    s("highlights")
  }else if mode=="vitae"{
    front(t:[Author biographies])
    if named{s("author-biography")}
  }else if mode=="author-photos"{
    front(t:[Author photographs])
    if named{s("author-photos")}
  }else if mode=="cover-letter"{
    front(t:[Cover letter])
    if named{s("cover-letter")}
  }else if mode=="graphical-abstract"{
    s("graphical-abstract")
  }else if mode=="supplement"{
    front(t:[Supplementary material])
    s("supplement")
    refs()
  }else{
    front()
    if named{authors-block()}
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join(", ")])}
    {
      if mode=="manuscript"{
        show figure.where(kind:image):set figure(alt:"Illustration")
        show figure.where(kind:image):f=>record(f)
        s("body")
        s("tables")
        s("figures")
        appendix()
      }else{
        s("body")
        s("tables")
        s("figures")
        appendix()
      }
    }
    if named{declarations()}
    section("Data availability","data-availability-blind")
    section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",if not named and has(s("ai-declaration-blind")){"ai-declaration-blind"}else if has(s("ai-declaration")){"ai-declaration"}else{"ai-declaration-blind"})
    refs()
    if has(s("highlights")){
      if mode=="review-copy"{section("Highlights","highlights")}else{notice([Highlights must be submitted separately. Select Highlights under Export file.])}
    }
    if has(s("graphical-abstract")){
      if mode=="review-copy"{section("Graphical abstract","graphical-abstract")}else{notice([Graphical abstract is supplied separately. Select Graphical abstract under Export file.])}
    }
    if named{
      section("Author biographies","author-biography")
      section("Author photographs","author-photos")
      section("Cover letter","cover-letter")
    }
    if has(s("supplement")){
      if mode=="review-copy"{section("Supplementary material","supplement")}else{notice([Supplementary material is submitted separately. Select Supplementary material under Export file.])}
    }
  }
}
