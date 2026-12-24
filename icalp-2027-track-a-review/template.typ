#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let people=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,header:none,numbering:"1",footer:context{
    if counter(page).get().first()>1{align(center,text(size:10pt,counter(page).display("1")))}
  })
  set text(font:latin-serif,lang:"en",size:11pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:2.25pt,spacing:2.25pt,first-line-indent:(amount:1em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading:h=>context{
    let nos=counter(heading).at(h.location())
    let tag=if h.numbering!=none and nos.len()>0{[#numbering(h.numbering,..nos) #h.body]}else{h.body}
    block(width:100%,above:if h.depth==1{12pt}else{8pt},below:5pt,sticky:true,{
      set par(first-line-indent:0pt)
      text(size:if h.depth==1{13pt}else{11pt},weight:"bold",tag)
    })
  }
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(supplement:auto)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt)
  show link:l=>{show regex("\\S{36,}"):p=>p.text.clusters().chunks(12).map(c=>c.join()).join(sym.zws);l}
  {
    set par(first-line-indent:0pt)
    align(center,text(size:17pt,weight:"bold",meta.title))
    if people.len()>0{
      v(8pt)
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
      let affs=people.map(units-of).flatten().dedup()
      align(center,people.map(a=>{
        let u=units-of(a).map(x=>str(affs.position(v=>v==x)+1)).join(",")
        [#a.name#if u!="" and affs.len()>1{super(u)}]
      }).join(", "))
      if affs.len()>0{v(5pt);align(center,affs.enumerate().map(((i,u))=>[#if affs.len()>1{super(str(i+1))}#u]).join(linebreak()))}
    }
    if "abstract" in slots{
      v(20pt)
      align(center, text(weight:"bold")[Abstract])
      block(above:6pt,slots.abstract)
    }
  }
  let ai=slots.at("ai-methodology",default:meta.at("ai_methodology",default:""))
  let app=slots.at("appendix",default:none)
  if slots.body!=[] or ai!="" or app!=none or (slots.at("bibliography",default:none) not in (none,[],[ ])){pagebreak(weak:true)}
  slots.body
  if ai!="" and ai!=[]{heading(outlined:false,numbering:none)[AI methodology];ai}
  if not meta.is_blind and "acknowledgements" in slots{
    heading(outlined:false,numbering:none)[Acknowledgements]
    slots.acknowledgements
  }
  if app!=none{
    counter(heading).update(0)
    set heading(numbering:(..nums)=>{
      let n=nums.pos()
      if n.len()>0{numbering("A.1",..n)}else{[]}
    })
    app
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
    heading(outlined:false,numbering:none)[References]
    render-bib(slots.bibliography,size:10pt,leading:2.25pt,entry-spacing:2.25pt)
  }
}
