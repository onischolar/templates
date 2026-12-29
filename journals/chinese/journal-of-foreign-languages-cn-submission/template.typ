#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
 set footnote.entry(indent:0pt,gap:4pt,clearance:8pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 let ok(x)=x!=none and x!=[] and x!=""
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let kai=zh-kai.slice(3)+zh-kai.slice(0,3)
 let a=if meta.is_blind{()}else{meta.authors}
 set document(title:meta.title,author:a.map(x=>x.name))
 let al(x)=x.affiliation_list.filter(u=>ok(u.name))
 let units=a.map(x=>al(x).map(u=>u.name)).flatten().dedup()
 let n(u)=units.position(y=>y==u)+1
 let en(u)={
  let v=a.map(al).flatten().find(x=>x.name==u and ok(x.at("name_en",default:none)))
  if v!=none{v.name_en}
 }
 let marker(x,english:false)=if units.len()>1{
  let names=al(x).map(u=>u.name).dedup().filter(u=>not english or en(u)!=none)
  if names.len()>0{super(names.map(u=>str(n(u))).join(","))}
 }
 let centerline(b,size:10.5pt,bold:false,face:zh-serif,below:8pt)=if ok(b){
  block(width:100%,sticky:true,below:below,{
   set par(first-line-indent:0pt,justify:false)
   align(center,text(font:face,size:size,weight:if bold{"bold"}else{"regular"},b))
  })
 }
 let p(l,b)=if ok(b){par([#l#b])}
 centerline(meta.title,size:16pt,bold:true)
 centerline(m("title_en"),size:14pt,bold:true,face:latin-serif)
 if a.len()>0{
  centerline(a.filter(x=>ok(x.name)).map(x=>[#x.name#marker(x)]).join("，"))
  if units.len()>0{centerline(units.map(u=>[#if units.len()>1{super(str(n(u)))}#u]).join("；"),size:9pt)}
  let ea=a.filter(x=>ok(x.at("name_en",default:none)))
  if ea.len()>0{
   centerline(ea.map(x=>[#x.name_en#marker(x,english:true)]).join(", "),face:latin-serif)
   let au=ea.map(x=>al(x).map(u=>u.name)).flatten().dedup()
   let eu=units.filter(u=>u in au and en(u)!=none)
   if eu.len()>0{centerline(eu.map(u=>[#if units.len()>1{super(str(n(u)))}#en(u)]).join("; "),size:9pt,face:latin-serif)}
  }
 }
 {
  set text(font:kai,size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  p([摘要：],s("abstract"))
  p([关键词：],meta.keywords_list.join("；"))
  p([Abstract: ],s("abstract-en"))
  p([Keywords: ],meta.keywords_en_list.join("；"))
 }
 set heading(numbering:"1.1")
 show heading:h=>block(sticky:true,width:100%,above:12pt,below:7.5pt,{
  set par(first-line-indent:0pt,justify:false)
  text(weight:"bold",h)
 })
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 slots.body
 if ok(s("appendix")){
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
 if not meta.is_blind{
  if ok(m("funding")){p([基金项目：],m("funding"))}
  if ok(s("acknowledgements")){p([致谢：],s("acknowledgements"))}
 }
 if slots.at("bibliography",default:none) not in (none,[]){
  block(above:10pt,below:7.5pt,width:100%,sticky:true,{
   set par(first-line-indent:0pt,justify:false)
   [参考文献]
  })
  {set par(first-line-indent:0pt,hanging-indent:16pt,leading:7.5pt,spacing:7.5pt);slots.at("bib_manual", default: none)}
  if slots.at("bib_entries",default:()).any(e=>e.label!=none){
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:16pt,leading:7.5pt,entry-spacing:7.5pt)
  }else{
    let entries=slots.bib_entries
    let rank(e)=e.at("order",default:e.index)
    let ens=entries.filter(e=>e.lang=="en").sorted(key:rank)
    let zhs=entries.filter(e=>e.lang=="zh").sorted(key:rank)
    let others=entries.filter(e=>e.lang not in ("en","zh")).sorted(key:rank)
    let listing=ens+zhs+others
    oni-bib-default(mode:"hanging",entries:listing,hanging-indent:16pt,leading:7.5pt,entry-spacing:7.5pt)
   }
  }
}
