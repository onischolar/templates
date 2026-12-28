#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let p=if meta.is_blind{()}else{meta.authors}
  let font=zh-serif
  let registry=p.map(a=>a.at("affiliation_list",default:())).flatten()
  let us(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(v=>v not in ("",none)).dedup()
  let units=p.map(us).flatten().dedup()
  let mid(it,f:font,z:12pt,w:"regular")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    text(font:f,size:z,weight:w,it)
  }))
  let line(k,it,f:font)=block(width:100%,{
    set text(font:f)
    set par(first-line-indent:0pt)
    [#strong(k)#it]
  })
  let names(english:false)={
    let authors=if english{p.filter(a=>a.at("name_en",default:"")!="")}else{p}
    if authors.len()>0{
      mid(authors.map(a=>{
        let no=us(a).map(u=>str(units.position(x=>x==u)+1))
        [#if english{a.name_en}else{a.name}#if no.len()>0{super(no.join(","))}]
      }).join(if english{", "}else{"，"}),f:if english{latin-serif}else{font})
    }
    let fallback=g("affiliations_en").split(regex("[;；]"))
    let data=units.enumerate().map(((i,u))=>{let v=registry.find(x=>x.at("name",default:"")==u and x.at("name_en",default:"") not in ("",none));
let x=if not english{u}else if v!=none{v.name_en}else{fallback.at(i,default:"")};
if x!=""{[#super(str(i+1))#x]}}).filter(x=>x!=none)
    if data.len()>0{mid(data.join(if english{"; "}else{"；"}),f:if english{latin-serif}else{font},z:10.5pt)}
  }
  set page(paper:"a4",margin:(x:22.5mm,y:25.4mm))
  set document(title:meta.title,author:p.map(a=>a.name))
  set text(font:font,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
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
  mid(meta.title,z:18pt,w:"bold"); names()
  let notes=if meta.is_blind{()}else{(([基金项目：],g("funding")),([通讯作者：],g("correspondence")),([作者简介：],g("biography"))).filter(x=>x.at(1)!="")}
  if notes.len()>0 or (not meta.is_blind and s("biography")!=[]){
    footnote(numbering:_=>[],{for (k,v) in notes{line(k,v)};if s("biography")!=[]{line([作者简介：],s("biography"))}})
    counter(footnote).update(0)
  }
  if s("abstract")!=[]{line([摘要：],s("abstract"))}
  if meta.keywords_list.len()>0{line([关键词：],meta.keywords_list.join("；"))}
  s("body")
  if not meta.is_blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  let refs=slots.at("bib_entries",default:())
  let bk(k,entries,manual:[])=if entries.len()>0 or manual!=[]{
    heading(numbering:none,k)
    {set text(size:10.5pt);set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt);manual}
    for e in entries{
      block(width:100%,breakable:true,{
        set text(size:10.5pt)
        set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt,justify:false)
        if e.target!=none{[#metadata(none)#label(e.target)]}
        if e.label==none{par(e.body)}else{grid(columns:(auto,1fr),column-gutter:.5em,e.label,par(e.body))}
      })
    }
  }
  bk([参考文献],refs,manual:slots.at("bib_manual", default: none))
  if g("title_en")!="" or s("abstract-en")!=[]{
    if g("title_en")!=""{mid(g("title_en"),f:latin-serif,z:14pt,w:"bold")}
    names(english:true)
    if s("abstract-en")!=[]{line([Abstract: ],s("abstract-en"),f:latin-serif)}
    if meta.keywords_en_list.len()>0{line([Keywords: ],meta.keywords_en_list.join("; "),f:latin-serif)}
  }
  if s("appendix")!=[]{
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
}
