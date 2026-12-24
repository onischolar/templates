#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let b=meta.is_blind
  let authors=if b{()}else{meta.authors}
  let names=authors.map(a=>a.name)
  let cam=meta.at("camera_ready",default:false)==true and not b
  let footer=if cam{none}else{context align(center,text(counter(page).display("1"),size:10pt))}
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:(x:.75in,y:1in),columns:2,header:none,footer:footer,footer-descent:24pt,numbering:none)
  set columns(gutter:.33in)
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,hyphenate:true,lang:"en")
  set par(leading:2pt,spacing:2pt,justify:true,first-line-indent:15pt)
  let front=align(center,{
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    text(meta.title,size:14pt,weight:"bold")
    if authors.len()>0{
      v(.375in)
      let units=authors.map(a=>a.at("affiliation",default:"")).dedup()
      let cards=units.map(u=>block({
        set text(size:12pt)
        set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
        let people=authors.filter(a=>a.at("affiliation",default:"")==u)
        align(center,{
          people.map(a=>a.name).join([, ])
          if u!=""{linebreak();emph(u)}
        })
      }))
      for row in cards.chunks(2){grid(columns:row.map(_=>1fr),column-gutter:12pt,..row);v(7pt)}
    }
  })
  context{
    let hgt=calc.max(2.5in,measure(front,width:7in).height + 30pt)
    place(top+left,scope:"parent",float:true,block(width:100%,height:hgt,align(horizon,front)))
  }
  set heading(numbering:"1.1")
  show heading:x=>context{
    let n=if x.level==1{12pt}else{10pt}
    let lead=if x.numbering==none{[]}else{[#counter(heading).display(x.numbering)#h(1em)]}
    block(sticky:true,above:8pt,below:5pt,{
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
      text(size:n,weight:"bold",[#lead#x.body])
    })
  }
  if "abstract" in slots{
    align(center,block(above:9pt,below:5pt,sticky:true,text([Abstract],size:12pt,weight:"bold")))
    slots.abstract
  }
  set figure.caption(separator:[: ])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show link:x=>{show regex("\S{45,}"):x=>x.text.clusters().chunks(10).map(c=>c.join()).join(sym.zws);x}
  slots.body
  let section(t,x)={heading(t,numbering:none);x}
  if not b and "acknowledgements" in slots{section([Acknowledgments],slots.acknowledgements)}
  if "ethics-considerations" in slots{section([Ethical Considerations],slots.at("ethics-considerations"))}
  if "open-science" in slots{section([Open Science],slots.at("open-science"))}
  if "appendix" in slots{section([Appendix],slots.appendix)}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){section([References],render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt,hanging-indent:16pt))}
}
