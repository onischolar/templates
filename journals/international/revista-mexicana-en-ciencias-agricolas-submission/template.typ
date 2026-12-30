#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:m("title"),author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:latin-sans,size:12pt,lang:"es",region:"MX",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set par.line(numbering:if m("line_numbers",default:true){n=>text(size:8pt,str(n))}else{none},numbering-scope:"page",number-margin:left,number-align:right,number-clearance:8pt)
  show table:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:22pt,below:12pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure(supplement:[Cuadro])
  show figure.caption:set text(weight:"bold",size:12pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  let field(label,body)=if has(body){
    heading(level:1,numbering:none,label)
    body
    parbreak()
  }
  if has(m("title")){block(width:100%,sticky:true,align(center,strong(m("title"))))}
  if has(m("title_en")){block(width:100%,sticky:true,align(center,strong(m("title_en"))))}
  if people.len()>0{
    block(width:100%,sticky:true,people.map(a=>[
      #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}
      #if a.at("corresponding",default:false){super("*")}
    ]).join([, ]))
    for (i,u) in orgs.enumerate(){
      [#super(str(i+1)) #u]
      parbreak()
    }
    for a in people{
      if has(a.at("email",default:"")){[#if a.at("corresponding",default:false){text("* Autor de correspondencia: ")}#a.email];parbreak()}
    }
  }
  field([Resumen],s("abstract"))
  if has(m("keywords_list",default:())){block(width:100%)[#strong[Palabras clave:] #m("keywords_list",default:()).join(", ")]}
  field([Abstract],if has(s("abstract-en")){text(lang:"en",s("abstract-en"))})
  if has(m("keywords_en_list",default:())){block(width:100%)[#strong[Keywords:] #m("keywords_en_list",default:()).join(", ")]}
  s("body")
  s("tables")
  s("figures")
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:[Anexo])
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context [Anexo #counter(heading).display("A") #it.body]
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  if not blind{field([Agradecimientos],s("acknowledgements"))}
  if has(s("bibliography")){
    heading(level:1,numbering:none)[Literatura citada]
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)
  }
}
