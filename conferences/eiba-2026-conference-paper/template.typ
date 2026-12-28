#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], (), [ ])
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let aff(a) = a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let title = g("title")
  let sect(c,k) = if has(s(k)) {heading(numbering:none,c);s(k)}
  let refs(size:12pt,lead:3pt,gap:3pt,hang:.5in) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[References]
      set text(size:size)
      slots.at("bib_manual",default:none)
      if slots.at("bib_entries",default:()).len()>0 {
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:hang,leading:lead,entry-spacing:gap)
      }
    }
  }
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show raw.where(block:true):oni-raw-block
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,align(center,strong(upper(h.body))))
  show heading.where(level:2):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,underline(text(weight:"regular",h.body)))
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  let fnum(f) = counter(figure.where(kind:f.kind)).at(f.location()).first()
  let dest(k,n) = label("conference-display-"+(if k==table{"table"}else{"image"})+"-"+str(n))
  show ref: r=>context {
    let f=r.element
    if f!=none and f.func()==figure and f.kind in (image,table) and query(<conference-deferred>).any(x=>x.value.origin==f.location()) {
      let name=if r.supplement==auto{f.supplement}else{r.supplement}
      link(dest(f.kind,fnum(f)),[#if name!=none{[#name ]}#numbering(f.numbering,fnum(f))])
    }else{r}
  }
  let mark(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=fnum(f)
    block(width:100%,above:6pt,below:6pt,align(center,link(dest(f.kind,n),[Insert #f.supplement #numbering(f.numbering,n) about here])))
    [#metadata((origin:f.location(),kind:f.kind,n:n,lab:numbering(f.numbering,n),body:p.body,title:p.title,translated:p.translated,note:p.note,supplement:f.supplement))<conference-deferred>]
  }
  let deferred(k)=context {
    for item in query(<conference-deferred>).map(x=>x.value).filter(x=>x.kind==k) {
      pagebreak(weak:true)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      [#metadata(none)#dest(k,item.n)]
      let caption()={
        if item.title!=none{
          block(width:100%,below:6pt,sticky:k==table,strong([#item.supplement #item.lab. #item.title]))
        }
      }
      if k==table{caption()}
      item.body
      if k==image{v(6pt);caption()}
      if item.translated!=none{block(above:6pt,item.translated)}
      if item.note!=none{block(above:6pt,item.note)}
    }
  }
  let nc=counter("conference-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:it=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:it.body))<conference-endnote>#link(label("conference-endnote-"+str(i)),super(str(i)))]
    }
  }
  let notes()=context{
    let entries=query(<conference-endnote>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Endnotes]
      for e in entries{block(width:100%,[#metadata(none)#label("conference-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
      if has(s("notes")){s("notes")}
    }
  }
  if has(title){block(width:100%,below:15.6pt,sticky:true,align(center,text(size:14pt,weight:"bold",title)))}
  if named{for a in authors{block(width:100%,align(center,[#a.name#if has(aff(a)){[, #aff(a)]}#if has(a.at("email",default:"")){[, #a.email]}]))}}
  if has(s("abstract")){sect("Abstract","abstract")}
  if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  {
    show figure.where(kind:image):mark
    show figure.where(kind:table):mark
    s("body")
  }
  if named{sect("Acknowledgments","acknowledgements");sect("Funding","funding");sect("Author Contributions","author-contributions");sect("Conflicts of Interest","conflicts")}
  notes()
  refs(size:10pt,lead:2pt,gap:2pt)
  deferred(table)
  deferred(image)
  sect("Tables","tables")
  sect("Figures","figures")
  if has(s("appendix")){
    pagebreak(weak:true)
    let ap=s("appendix")
    let pieces=if ap.has("children"){ap.children}else{(ap,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(start,stop).join()
      }
    }
  }
}
