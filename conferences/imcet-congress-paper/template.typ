#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)

  set page(paper:"a4",margin:(top:30mm,bottom:20mm,left:25mm,right:20mm),header:none,
    footer:context{align(center,text(font:("Times New Roman",)+latin-serif,size:11pt,counter(page).display()))},
    footer-descent:6pt)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1cm,all:true),leading:1.65pt,spacing:12.65pt)
  set heading(numbering:none)
  show heading:it=>context{block(width:100%,above:12.65pt,below:12.65pt,sticky:true,{
    set text(size:11pt,weight:if it.level<=2{"bold"}else{"regular"})
    set par(justify:false,first-line-indent:0pt)
    let value=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location())) #it.body]}else{it.body}
    if it.level==1{align(center,upper(value))}else if it.level==2{value}else if it.level==3{underline(value)}else{value}
  })}
  show:oni-figures
  show figure.caption:set text(size:11pt,weight:"regular")
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:12.65pt,below:12.65pt)
  set figure(gap:12.65pt)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:3pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:t=>align(center,block(breakable:true,stroke:(bottom:.5pt),t))
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  set math.equation(numbering:"(1)",supplement:[Equation])
  show math.equation.where(block:true):set align(left)
  show math.equation.where(block:true):it=>pad(left:1cm,it)
  set list(indent:0pt,body-indent:.5cm)
  set enum(indent:0pt,body-indent:.5cm)
  show list:set par(first-line-indent:0pt)
  show enum:set par(first-line-indent:0pt)
  let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  let who=g("corresponding_author_number",d:1)
  let contact=authors.at(who - 1,default:none)
  {
    set par(justify:false,first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
    if has(meta.title){v(37.95pt);block(width:100%,align(center,text(weight:"bold",upper(meta.title))));v(12.65pt)}
    if named and authors.len()>0{
      let names=authors.enumerate().map(((i,a))=>{
        let bits=a.name.split(" ").filter(x=>x!="")
        let family=bits.at(-1,default:"")
        let given=bits.slice(0,calc.max(0,bits.len() - 1)).map(x=>upper(x.clusters().first())+".").join("")
        let indices=unit(a).map(u=>str(units.position(x=>x==u)+1))
        let mark=indices+if i==who - 1{("*",)}else{()}
        [#given#if given!=""{[ ]}#family#if mark.len()>0{super(mark.join(","))}]
      })
      block(width:100%,align(center,names.join(", ")))
      v(12.65pt)
      for (i,u) in units.enumerate(){
        block(width:100%,align(center,text(style:"italic",[#super(str(i+1)) #u])))
        if contact!=none and unit(contact).contains(u) and has(contact.at("email",default:"")){
          block(width:100%,align(center,text(style:"italic",[(\*Corresponding Author: #contact.email)])))
        }
      }
      if contact!=none and unit(contact).len()==0 and has(contact.at("email",default:"")){
        block(width:100%,align(center,text(style:"italic",[(\*Corresponding Author: #contact.email)])))
      }
    }
  }
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    {set par(first-line-indent:0pt);s("abstract")}
  }
  if meta.keywords_list.len()>0{
    block(width:100%,above:12.65pt,sticky:true,{
      set par(first-line-indent:0pt)
      [*Keywords:* #meta.keywords_list.join(", ")]
    })
  }
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  s("body");s("tables");s("figures")
  if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:11.5pt,below:1.5pt,sticky:true,align(center,text(size:11pt,weight:"bold",[APPENDIX #letter. #upper(it.body)])))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:12.65pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
}
