#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let get(k)=meta.at(k,default:"")
  let has(x)=x not in ("",none,[],())
  let private=get("is_blind")==true
  let people=if private {()} else {meta.at("authors",default:())}
  let name(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  let email(x)=link("mailto:"+x,x.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:people.map(name))
  set page(paper:"a4",margin:(left:72pt,right:72pt,top:54pt,bottom:63pt))
  set text(font:latin-serif.at(1),size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:2.6pt,spacing:2.6pt,first-line-indent:(amount:8mm,all:true),justify:true)
  set heading(numbering:none)
  show heading:it=>block(width:100%,above:8pt,below:3pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    text(size:12pt,top-edge:12pt,bottom-edge:0pt,weight:if it.level==1 {"bold"} else {"regular"},style:if it.level==1 {"normal"} else {"italic"},it.body)
  })
  show ref:it=>if it.element!=none and it.element.func()==heading {
    link(it.element.location(),it.element.body)
  } else {it}
  show table:set par(first-line-indent:0pt,justify:false)
  set table(inset:(x:4pt,y:3pt),stroke:(x,y)=>if y==0 {(top:.5pt,bottom:.5pt)} else {none})
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.where(kind:image):set block(above:6pt,below:6pt)
 show figure.where(kind:image):it=>context {
   let step=text.size + par.leading
   if it.placement==none {block(above:step,below:step,it)}
   else {set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()));it}
 }
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  {
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,align(left,text(size:16pt,top-edge:13pt,weight:"bold",meta.title)))
    if people.len()>0 {
      v(19pt)
      align(right,block(width:100%,{
        set par(leading:3pt,spacing:3pt)
        text(size:14pt,top-edge:14pt,weight:"bold",people.map(a=>[#name(a)#if a.at("corresponding",default:false) {super([\*])}]).join([, ]))
        let units=people.map(aff).flatten().dedup()
        if units.len()>0 {
          v(17pt);text(style:"italic",units.join(linebreak()))
        }
        let emails=people.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))).map(a=>a.email).dedup()
        if emails.len()>0 {v(17pt);strong([(E-mail: #emails.map(email).join([, ]))])}
      }))
    }
  }
  if "abstract" in slots {
    heading(level:1,[Abstract])
    slots.abstract
  }
  if has(get("keywords_list")) {
    block(width:100%,above:8pt,{
      set par(first-line-indent:0pt,justify:false)
      [#strong[Keywords:] #get("keywords_list").join(", ")]
    })
  }
  slots.body
  if not private and "acknowledgements" in slots {
    heading(level:1,[Acknowledgement])
    slots.acknowledgements
  }
  if slots.at("bibliography",default:none) not in (none,[]) {
    heading(level:1,[References])
    { {set par(first-line-indent:0pt,leading:2.6pt,spacing:2.6pt,hanging-indent:0.5in);
slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:0.5in,leading:2.6pt,entry-spacing:2.6pt)}}
  }
  if "appendix" in slots {slots.appendix}
}
