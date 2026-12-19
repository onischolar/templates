#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  let cn=zh-serif
  let lead=8pt
  let title(t,f:cn,size:16pt)=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    text(font:f,size:size,weight:"bold",t)
  }))
  let field(key,value,font:cn)=block(width:100%,{
    set text(font:font)
    set par(first-line-indent:0pt)
    [#strong(key)#value]
  })
  set page(paper:"a4",margin:25.4mm,header:context{counter(footnote).update(0)})
  set document(title:meta.title,author:a.map(x=>x.name))
  set text(font:cn,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:lead,spacing:lead)
  set footnote(numbering:"①")
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  set heading(numbering:(..v)=>{
    let n=v.pos();let i=n.last()
    if n.len()==1{numbering("一、",i)}else if n.len()==2{numbering("（一）",i)}else if n.len()==3{numbering("1.",i)}else{numbering("(1)",i)}
  })
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:10pt,below:8pt)
  show heading.where(level:1):set align(center)
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):it=>pad(left:2em,it)
  set figure.caption(separator:h(.5em))
  show figure.caption:set par(first-line-indent:0pt,justify:false)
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
  let units=a.map(x=>us(x.at("affiliation",default:""))).flatten().dedup()
  let authors(english:false)={
    let live=if english{a.filter(x=>x.at("name_en",default:"")!="")}else{a}
    if live.len()>0{
      align(center,live.map(x=>{
        let ids=us(x.at("affiliation",default:"")).dedup().map(u=>str(units.position(k=>k==u)+1))
        [#if english{x.name_en}else{x.name}#if ids.len()>0{super(ids.join(","))}]
      }).join("　"))
    }
    let listed=if english and a.len()>0{g("affiliations_en").split(regex("[;；]")).filter(x=>x!="")}else if english{()}else{units}
    if listed.len()>0{align(center,text(size:10.5pt,listed.enumerate().map(((i,u))=>[#super(str(i+1))#u]).join("；")))}
  }
  title(meta.title)
  if a.len()>0{
    v(6pt);authors()
    if g("funding")!=""{field([基金项目：],g("funding"))}
  }
  if s("abstract")!=[]{v(8pt);field([摘要：],s("abstract"))}
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
  if g("jel")!=""{field([JEL分类号：],g("jel"))}
  let run=counter("fourth-heading")
  let body=s("body")
  let queue=body.at("children",default:(body,))
  let after=false
  for q in queue {
    if q.func()==heading{
      let dep=q.at("level",default:q.at("depth",default:1))
      if dep>=4{
        run.step()
        let tag=q.at("label",default:none)
        if tag!=none{[#metadata(none)#tag]}
        context [#strong[#run.display("(1)") #q.body] #h(.5em)]
        after=true
      }else{
        run.update(0)
        after=false
        q
      }
    }else if not (after and q.func()==parbreak){
      q
      after=false
    }
  }
  if s("appendix")!=[]{heading(numbering:none)[附录];s("appendix")}
  if not meta.is_blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=slots.at("bib_entries",default:())
  if refs.len()>0{
    heading(numbering:none)[参考文献]
    for e in refs{
      block(width:100%,breakable:true,{
        set par(first-line-indent:0pt,hanging-indent:2em,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        par(hanging-indent:24pt,e.body)
      })
    }
  }
  if g("title_en")!="" or s("abstract-en")!=[]{
    if g("title_en")!=""{title(g("title_en"),f:latin-serif,size:14pt)}
    authors(english:true)
    if s("abstract-en")!=[]{field([Abstract: ],s("abstract-en"),font:latin-serif)}
    if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "),font:latin-serif)}
  }
}
