#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let aa=if named{meta.authors}else{()}
  let ms=meta.lang_code=="ms"
  let tr(e,m)=if ms{m}else{e}
  let mode=g("export_mode",d:"main")
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let affs(a)=a.affiliation_list.map(x=>x.name).filter(has).dedup()
  set document(title:meta.title,author:aa.map(a=>a.name))
  show:oni-academic-defaults.with(quote-inset:(x:10mm))
  show:oni-figures.with(layout:p=>{
    oni-figure-layout(p)
    v(7pt)
  })
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:true)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:h=>block(width:100%,sticky:true,above:27.6pt,below:15.6pt,align(left,if h.level==1{strong(upper(h.body))}else if h.level==2{strong(h.body)}else{emph(h.body)}))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,justify:false)
  set figure(gap:6pt)
  show figure.caption:c=>context block(width:100%,sticky:c.kind==table,above:6pt,below:6pt,align(left, [#strong[#c.supplement #if c.numbering!=none{[#c.counter.display(c.numbering).]}] #c.body]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Jadual]))
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Rajah]))
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt)
  let title(c,other:false)=if has(c){block(width:100%,sticky:true,above:15.6pt,below:15.6pt,align(center,if other{emph(strong(c))}else{strong(c)}))}
  let people(full:false)=if named and aa.len()>0{
    block(width:100%,above:15.6pt,below:15.6pt,align(center,{
      set par(justify:false,first-line-indent:0pt)
      let names=aa.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}])
      names.join([, ],last:[ & ])
      for a in aa{
        parbreak()
        if affs(a).len()>0{affs(a).join("; ")}
        if full and has(a.at("email",default:"")){[ — #a.email]}
        if full and has(a.at("orcid",default:"")){[ — ORCID: #a.orcid]}
      }
    }))
  }
  let heading-label(c)=block(width:100%,sticky:true,above:27.6pt,below:15.6pt,strong(c))
  let abstract(c,k,lang)=if has(c) or has(k){
    set text(lang:lang)
    if has(c){
      block(width:100%,sticky:true,above:15.6pt,below:15.6pt,align(left,strong(if lang=="ms"{[Abstrak]}else{[Abstract]})))
      if lang=="en" and ms{emph(c)}else{c}
      parbreak()
    }
    if has(k){block(width:100%,above:15.6pt,[#strong(if lang=="ms"{[Kata kunci:]}else{[Keywords:]}) #k])}
  }
  let ack()=if named{
    let a=(s("acknowledgements"),s("funding")).filter(has)
    if a.len()>0{heading-label(tr([Acknowledgement],[Penghargaan]));a.join(parbreak())}
    if has(s("author-contributions")){heading-label(tr([Author contributions],[Sumbangan pengarang]));s("author-contributions")}
  }
  let nc=counter("wacana-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:f.body))<wacana-endnote>#link(label("wacana-note-"+str(i)),super(str(i)))]
    }
  }

  title(meta.title)
  if has(g("title_other")){title(g("title_other"),other:true)}
  people(full:mode!="main")
  if mode=="title-page"{
    if named and has(s("correspondence")){s("correspondence");parbreak()}
    ack()
    return
  }
  let keys=meta.keywords_list.join(", ")
  let en=if ms{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
  let ml=if ms{combine(s("abstract"),s("abstract-ms"))}else{s("abstract-ms")}
  if ms{abstract(ml,keys,"ms");abstract(en,g("keywords_other"),"en")}
  else{abstract(en,keys,"en");abstract(ml,g("keywords_other"),"ms")}
  if mode=="complete" and named and has(s("correspondence")){s("correspondence");parbreak()}
  if mode=="main" and named and (has(s("correspondence")) or has(s("acknowledgements")) or has(s("funding")) or has(s("author-contributions"))){
    block(width:100%,above:15.6pt,below:15.6pt,text(size:10pt,tr([Additional author information and acknowledgements are in the separate title page.],[Maklumat pengarang dan penghargaan disertakan pada halaman judul berasingan.])))
  }
  for k in ("body","figures","tables"){if has(s(k)){s(k);parbreak()}}
  if mode=="complete"{ack()}
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#tr([Appendix],[Lampiran]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:tr([Appendix],[Lampiran]))
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:27.6pt,below:15.6pt,strong([#counter(heading).display(h.numbering). #h.body]))
    }
    let part(run)=if run.len()>0{context{
      let a=numbering("A",calc.max(1,counter(heading).get().first()))
      set figure(numbering:n=>a+str(n))
      set math.equation(numbering:n=>[(#a#n)])
      run.join()
    }}
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    let run=()
    if not nodes.any(x=>x.func()==heading and x.depth==1){heading[ ]}
    for x in nodes{
      if x.func()==heading and x.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        x
      }else{run.push(x)}
    }
    part(run)
  }
    context {
    let entries=query(<wacana-endnote>).map(m=>m.value)
    if entries.len()>0 or has(s("notes")){
      heading-label(tr([Endnotes],[Nota akhir]))
      set text(size:12pt)
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      for e in entries{block(width:100%,[#metadata(none)#label("wacana-note-"+str(e.index))#super(str(e.index)) #e.body])}
      if has(s("notes")){s("notes")}
    }
  }

  if has(s("bibliography")){
    heading-label(tr([References],[Rujukan]))
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12.7mm)
  }
}
