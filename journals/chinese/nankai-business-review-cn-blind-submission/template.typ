
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let blind=meta.at("is_blind",default:meta.at("mode",default:"review")=="review")
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let p=if blind{()}else{meta.authors}
  let font=zh-serif
  let us(a)=a.affiliation_list.map(u=>u.name).filter(x=>x!="")
  let units=p.map(us).flatten().dedup()
  let mid(it,f:font,z:10.5pt,w:"regular")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    text(font:f,size:z,weight:w,it)
  }))
  let line(k,it,f:font)=block(width:100%,{
    set text(font:f)
    set par(first-line-indent:0pt)
    [#strong(k)#it]
  })
  let names()={
    let authors=p
    if authors.len()>0{
      mid(authors.map(a=>{
        let no=us(a).dedup().map(u=>str(units.position(x=>x==u)+1))
        [#a.name#if no.len()>0{super(no.join(","))}]
      }).join("，"))
    }
    if units.len()>0{mid(units.enumerate().map(((i,x))=>[#super(str(i+1))#x]).join("；"),z:9pt)}
  }
  set page(paper:"a4",margin:25.4mm)
  set document(title:meta.title,author:p.map(a=>a.name))
  set text(font:font,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:(..v)=>{
    let n=v.pos();let i=n.last()
    if n.len()==1{numbering("一、",i)}else if n.len()==2{numbering("1.",i)}else if n.len()==3{numbering("（1）",i)}else{numbering("①",i)}
  })
  show heading:set text(font:zh-strong,weight:"bold")
  show heading:set block(above:8pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption:set text(size:10.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:9pt)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry: _=>[]
  let nt=counter("nbr-endnotes")
  show footnote:it=>{
    nt.step()
    [#metadata(it.body)<nbr-note>#context{
      let i=nt.get().first()
      super(link(label("nbr-note-"+str(i)),numbering("①",i)))
    }]
  }
  if g("output_part")=="case" and s("case-contribution")!=[]{
    mid([案例研究贡献说明],z:16pt,w:"bold")
    mid(meta.title,z:14pt,w:"bold")
    s("case-contribution")
  }else{
    mid(meta.title,z:16pt,w:"bold")
    if p.len()>0 {names()}
    if s("abstract")!=[]{line([摘要：],s("abstract"))}
    if s("case-contribution")!=[]{line([案例研究贡献说明：],[此栏须单独提交，请在稿件设置中选择「案例研究贡献说明」导出。])}
    if meta.keywords_list.len()>0{line([关键词：],meta.keywords_list.join("；"))}
    let body=s("body")
    for x in body.at("children",default:(body,)){
      if x.func()==heading and (x.body==[引言] or x.body==[绪论]){
        {
          show heading:h=>block(above:8pt,below:6pt,sticky:true,strong(h.body))
          keep-label(x,heading(level:1,numbering:none,x.body))
        }
      }else{x}
    }
    if not blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
    let refs=slots.at("bib_entries",default:())
    if slots.at("bibliography",default:none) not in (none,[],[ ]) {
      heading(numbering:none)[参考文献]
      render-bib(slots.at("bib_manual", default: none),size:9pt,leading:5pt,entry-spacing:5pt)
      for e in refs{
        block(width:100%,breakable:true,{
          set text(size:9pt)
          set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
          if e.target!=none{[#metadata(none)#label(e.target)]}
          if e.label==none{par(e.body)}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,par(e.body))}
        })
      }
    }
    context{
      let nn=query(<nbr-note>)
      if nn.len()>0{
        heading(numbering:none)[注释]
        for (i,n) in nn.enumerate(){
          block(width:100%,breakable:true,{
            set par(first-line-indent:0pt,justify:false)
            [#metadata(none)#label("nbr-note-"+str(i+1))#numbering("①",i+1) #n.value]
          })
        }
      }
    }
    if g("title_en")!=""{mid(g("title_en"),f:latin-serif,z:14pt,w:"bold")}
    if s("abstract-en")!=[]{line([Abstract: ],s("abstract-en"),f:latin-serif)}
    if meta.keywords_en_list.len()>0{line([Keywords: ],meta.keywords_en_list.join("; "),f:latin-serif)}
    if s("appendix")!=[]{render-appendix(s("appendix"))}
  }
}
