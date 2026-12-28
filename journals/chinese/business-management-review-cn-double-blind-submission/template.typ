
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  let cn=zh-serif
  let lead=6.5pt
  let title(t,f:cn,size:14pt)=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    text(font:f,size:size,weight:"bold",t)
  }))
  let field(key,value,font:cn)=block(width:100%,{
    set text(font:font)
    set par(first-line-indent:0pt)
    [#strong(key)#value]
  })
  set page(paper:"a4",margin:25.4mm,header:context{counter(footnote).update(0)})
  set document(title:meta.title)
  set text(font:cn,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:lead,spacing:lead)
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  set heading(numbering:(..v)=>{
    let n=v.pos();let i=n.last()
    if n.len()==1{numbering("一、",i)}else if n.len()==2{numbering("1.",i)}else if n.len()==3{numbering("（1）",i)}else{numbering("1）",i)}
  })
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:10pt,below:8pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(font:cn,size:14pt,weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set text(size:9pt)
  show table:set text(size:9pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图],gap:5pt)
  let registry=meta.at("affiliations",default:()).filter(x=>not repr(x).starts-with("\"")).map(x=>x.name)
  let us(x)={
    if x==""{()}else if x in registry{(x,)}else{
      let first=registry.sorted(key:u=>-u.len()).find(u=>x.starts-with(u+", "))
      if first==none{x.split(regex("[;；]")).filter(u=>u!="")}else{(first,)+us(x.slice(first.len()+2))}
    }
  }
  let units=a.map(x=>x.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup()).flatten().dedup()
  let chinese-summary()={
    if s("abstract")!=[]{field([内容提要：],s("abstract"),font:zh-kai)}
    if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("　"),font:zh-kai)}
    if g("clc")!=""{field([中图分类号：],g("clc"),font:zh-kai)}
  }
  let title-zh()={
    title(meta.title)
    if g("subtitle")!=""{align(center,text(size:12pt)[——#g("subtitle")])}
  }
  if a.len()>0{
    title-zh()
    v(8pt)
    align(center,a.map(x=>{
      let n=x.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup().dedup().map(u=>str(units.position(k=>k==u)+1))
      [#x.name#if n.len()>0{super(n.join(","))}]
    }).join("　"))
    if units.len()>0{align(center,units.enumerate().map(((i,k))=>[#super(str(i+1))#k]).join("；"))}
    v(8pt);chinese-summary()
    {
      set text(size:9pt)
      if g("bio")!=""{field([作者简介：],g("bio"))}
      if g("correspondence")!=""{field([联系方式：],g("correspondence"))}
      if g("funding")!=""{field([基金项目：],g("funding"))}
      if s("acknowledgements")!=[]{field([致谢：],s("acknowledgements"))}
    }
    pagebreak(weak:true)
  }
  title-zh();v(8pt);chinese-summary()
  let r3=counter("third-heading")
  let r4=counter("fourth-heading")
  let body=s("body")
  let queue=body.at("children",default:(body,))
  let after=false
  for q in queue {
    if q.func()==heading{
      let dep=q.at("level",default:q.at("depth",default:1))
      if dep>=3{
        let run=if dep==3{r3}else{r4}
        if dep==3{r4.update(0)}
        run.step()
        let tag=q.at("label",default:none)
        if tag!=none{[#metadata(none)#tag]}
        context [#strong[#run.display(if dep==3{"（1）"}else{"1）"}) #q.body] #h(.5em)]
        after=true
      }else{
        r3.update(0);r4.update(0)
        after=false
        q
      }
    }else if not (after and q.func()==parbreak){
      q
      after=false
    }
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if s("appendix")not in (none,[],[ ]){render-appendix(s("appendix"), bare:{heading(numbering:none)[附录]})}
  let refs=slots.at("bib_entries",default:())
  if slots.bibliography not in (none,[],[ ]){
    heading(numbering:none)[参考文献]
    slots.at("bib_manual", default: none)
    for e in refs{
      block(width:100%,breakable:true,{
        set par(first-line-indent:0pt,hanging-indent:2em,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{par(e.body)}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,par(e.body))}
      })
    }
  }
  if g("title_en")!="" or s("abstract-en")!=[]{
    pagebreak(weak:true)
    if g("title_en")!=""{title(g("title_en"),f:latin-serif,size:14pt)}
    if s("abstract-en")!=[]{field([Abstract: ],s("abstract-en"),font:latin-serif)}
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "),font:latin-serif)}
  }
}
