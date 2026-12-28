#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let a4=meta.at("a4",default:false)==true
  let w=if a4{210mm}else{8.5in}
  let sheet-height=if a4{297mm}else{11in}
  let bp=72/72.27*1pt
  let pitch=20.88*bp
  let lines=calc.round((sheet-height - 2in)/pitch)
  let height=(lines - 1)*pitch + 12*bp
  let y=(sheet-height - height)/2
  set document(title:meta.title,author:authors.map(a=>a.name))
  let running=meta.at("running_mark",default:"")
  set page(width:w,height:sheet-height,margin:(x:1in,y:y),footer:none,numbering:none,header-ascent:52%,header:context{
    set text(font:latin-serif,size:8*bp,lang:"en")
    set par(first-line-indent:0pt)
    grid(columns:(1fr,auto),align:(left,right),upper(running),str(counter(page).get().first()))
  })
  set text(font:latin-serif,lang:"en",size:12*bp,top-edge:.8em,bottom-edge:-.2em,hyphenate:true)
  set par(justify:true,leading:pitch - 12*bp,spacing:pitch - 12*bp,first-line-indent:(amount:12*bp,all:true))
  let nums=(..a)=>{
    let n=a.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:nums)
  let caps(c)={show regex("[a-z]+"):x=>text(size:.8em,upper(x.text));c}
  let titled(h)=context{
    if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}else{h.body}
  }
  show heading.where(depth:1):h=>block(width:100%,sticky:true,above:18pt,below:12.5pt,{
    set par(first-line-indent:0pt)
    align(center,text(size:12*bp,weight:"regular",caps(titled(h))))
  })
  show heading.where(depth:2):h=>block(sticky:true,above:18pt,below:12.5pt,{
    set par(first-line-indent:0pt)
    text(size:12*bp,style:"italic",weight:"regular",titled(h))
  })
  show heading.where(depth:3):h=>context{
    let n=counter(heading).at(h.location())
    text(size:12*bp,weight:"regular",style:"italic",[#if h.numbering!=none {numbering(h.numbering,..n)} #h.body: ])
  }
  show heading.where(depth:4):it=>context{
    let n=counter(heading).at(it.location())
    [#h(12*bp)#text(size:12*bp,weight:"regular",style:"italic",[#if it.numbering!=none {numbering(it.numbering,..n);h(.3em)}#it.body: ])]
  }
  set math.equation(numbering:"(1)",number-align:end)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9*bp)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
  show figure.caption.where(position:top):it=>context align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:2pt)
    [#it.supplement #it.counter.display(it.numbering)]
    linebreak()
    caps(it.body)
  }))
  show table:set text(size:9*bp)
  show table:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:2pt,y:2pt))
  show footnote.entry:set text(size:9*bp)
  show footnote.entry:set par(first-line-indent:0pt)
  show link:l=>{
    show regex("\\S{30,}"):x=>x.text.clusters().chunks(8).map(s=>s.join()).join(sym.zws)
    l
  }
  show footnote.entry:set par(leading:6.7*bp)
  {
    set par(first-line-indent:0pt,leading:3pt,spacing:0pt,justify:false)
    set text(top-edge:.8em,bottom-edge:-.2em)
    v(-18pt)
    align(center,block(sticky:true,text(size:24*bp,meta.title)))
    if authors.len()>0{
      v(18.25*bp)
      align(center,block(sticky:true,text(size:14*bp,authors.map(a=>a.name).join(", ",last:if authors.len()==2{" and "}else{", and "})) ))
      let split(u)=u.split(regex(";\\\\s*")).filter(x=>x!="")
      let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
      let units=authors.map(membership).flatten().dedup()
      let fund=meta.at("funding",default:"")
      let note=(
        ..units.map(u=>{
          let names=authors.filter(a=>u in membership(a)).map(a=>a.name)
          [#names.join(", ",last:" and ") #if names.len()==1{[is]}else{[are]} with #u.]
        }),
        ..authors.filter(a=>a.at("email",default:"")!="").map(a=>{
          let em=a.at("email")
          [#a.name: #link("mailto:"+em,em).]
        }),
        if fund!=""{fund},
      ).filter(v=>v!=none)
      if note.len()>0{footnote(numbering:n=>none,note.join(parbreak()));counter(footnote).update(0)}
    }
  }
  let abstracts=("abstract","abstract-en").map(k=>slots.at(k,default:none)).filter(x=>x!=none and x!=[])
  let terms=(meta.keywords_list+meta.keywords_en_list).dedup()
  let frontpart(label,content,above)=block(width:100%,above:above,below:4pt,{
    set text(size:10*bp)
    set par(leading:8*bp,spacing:8*bp,first-line-indent:(amount:18*bp,all:true))
    align(center,block(sticky:true,below:17pt,{set par(first-line-indent:0pt);strong(label)}))
    block(width:100%,inset:(x:24*bp),[ #h(18*bp)#content])
  })
  if abstracts.len()>0{frontpart([Abstract],abstracts.join(parbreak()),if authors.len()>0{73*bp}else{50*bp})}
  if terms.len()>0{frontpart([Index Terms],terms.join(", ")+".",26*bp)}
  oni-run-in-headings(slots.body,levels:(3,4))
  if "appendix" in slots {
    let a=slots.appendix
    let count=a.fields().at("children",default:(a,)).filter(x=>x.func()==heading and x.depth==1).len()
    counter(heading).update(0)
    if count<=1 {
      heading(numbering:none)[Appendix]
      set heading(numbering:none)
      oni-run-in-headings(a,levels:(3,4))
    } else {
      let app-num(..n)={
        let ns=n.pos()
        if ns.len()==1 {[Appendix #numbering("A",ns.first())]}else{numbering("A.1",..ns)}
      }
      set heading(numbering:app-num,supplement:[Appendix])
      oni-run-in-headings(a,levels:(3,4))
    }
  }
  if not blind and "acknowledgements" in slots{heading(numbering:none)[Acknowledgment];slots.acknowledgements}
  if slots.bibliography!=none{heading(numbering:none)[References];render-bib(slots.bibliography,size:9*bp,leading:6.7*bp,entry-spacing:0pt)}
}
