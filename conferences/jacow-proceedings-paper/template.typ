#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let people=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:595pt,height:792pt,margin:(left:20mm,right:595pt-190mm,top:19mm,bottom:19mm),columns:2,header:none,footer:none,numbering:none)
  set columns(gutter:5mm)
  set text(font:latin-serif,lang:"en",size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.5pt,spacing:1.5pt,first-line-indent:(amount:3.3mm,all:true),justify:true)
  let cases=("keV","MeV","GeV","TeV","GHz","MHz","kHz","SwissFEL","SuperKEKB","FCC-hh")+meta.at("case_sensitive_terms",default:"").split(regex("\s*,\s*"))
  let caps(c)={
    show regex("[A-Za-z][A-Za-z0-9-]*"): w=>if w.text in cases{w.text}else{upper(w.text)}
    c
  }
  set heading(numbering:none)
  let major(s)=block(width:100%,above:9.5pt,below:4.8pt,sticky:true,{
    set par(first-line-indent:0pt)
    align(center,text(size:12pt,weight:"bold",hyphenate:false,caps(s)))
  })
  let minor(s)=block(width:100%,above:6.7pt,below:3.8pt,sticky:true,{
    set par(first-line-indent:0pt)
    text(size:12pt,style:"italic",hyphenate:false,s)
  })
  show heading:h=>if h.depth==1{major(h.body)}else if h.depth==2{minor(h.body)}else{h.body}
  show raw.where(block:true):oni-raw-block
  set enum(spacing:1.5pt)
  set list(spacing:1.5pt)
  set math.equation(numbering:"(1)",number-align:end)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    set par(first-line-indent:0pt,spacing:1.5pt)
    let p=if c.numbering==none{[]}else{[#c.supplement #c.counter.display(c.numbering): ]}
    let cbody=c.body
    let x=if c.kind==table{[#p#cbody]}else{
      let s=cbody.at("text",default:"")
      [#p#cbody#if s!="" and not (s.ends-with(".") or s.ends-with("?") or s.ends-with("!")){[.]}]
    }
    layout(l=>block(sticky:c.kind == table,width:100%,if measure(x).width<=l.width{align(center,x)}else{x}))
  }
  set figure(gap:4pt)
  set table(stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}),inset:(x:3pt,y:2pt))
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show link:l=>{
    show regex("\\S{28,}"):p=>p.text.clusters().chunks(9).map(x=>x.join()).join(sym.zws)
    l
  }
  let supported=if meta.is_blind{[]}else{slots.at("funding",default:[])}
  let note=if meta.is_blind{[]}else{slots.at("author-note",default:[])}
  let contacts=people.enumerate().map(((i,a))=>{
    let e=a.at("email",default:"")
    let v=(if i==0{note}else{[]},if e!=""{[email: #e]}else{[]}).filter(x=>x!=[])
    (person:i,notes:v)
  }).filter(x=>x.notes.len()>0)
  let marks=([†],[‡],[§],[¶],[‖])
  let contact-mark(i)=marks.at(i,default:text(str(i+1)))
  let titlebox={
    set par(first-line-indent:0pt)
    v(3pt)
    align(center,text(size:14pt,weight:"bold",hyphenate:false,[#caps([#meta.title])#if supported!=[]{super(link(<jacow-title-funding>)[\*])}]))
    if people.len()>0{
      let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
      let affs=people.map(membership).flatten().dedup()
      v(10pt)
      align(center,text(size:12pt,people.enumerate().map(((i,a))=>{
        let u=membership(a)
        let k=contacts.position(x=>x.person==i)
        let a-num=if affs.len()>1{u.map(a=>str(affs.position(x=>x==a)+1)).join(",")}else{""}
        let a-link=if k!=none{link(label("jacow-title-contact-"+str(k)),contact-mark(k))}else{[]}
        [#a.name#if k!=none or a-num!=""{super([#a-link#if k!=none and a-num!=""{[,]}#a-num])}]
      }).join(", ")))
      if affs.len()>0{
        align(center,text(size:12pt,affs.enumerate().map(((i,u))=>[#if affs.len()>1{super(str(i+1))}#u]).join(linebreak())))
      }
    }
    v(10pt)
  }
  place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,titlebox))
  if supported!=[] or contacts.len()>0{
    place(bottom,float:true,clearance:4pt,block(width:100%,{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:1.25pt,spacing:1.25pt)
      line(length:38mm,stroke:.4pt);v(1.5pt)
      if supported!=[]{[#metadata(none)<jacow-title-funding>\* #supported];parbreak()}
      for (j,x) in contacts.enumerate(){
        [#metadata(none)#label("jacow-title-contact-"+str(j))#contact-mark(j) #x.notes.join(parbreak())]
        parbreak()
      }
    }))
  }
  if "abstract" in slots{
    block(width:100%,below:3.8pt,sticky:true,text(size:12pt,style:"italic")[Abstract])
    slots.abstract
  }
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let write(textflow)={
    let items=nodes(textflow)
    let i=0
    while i < items.len(){
      let x=items.at(i)
      i+=1
      if x.func()==heading and x.depth>=3{
        let off=items.slice(i).position(t=>t.func()!=parbreak)
        let j=if off==none{items.len()}else{i+off}
        let end=items.slice(j).position(t=>t.func() in (parbreak,heading,figure,math.equation,list,enum))
        let k=if end==none{items.len()}else{j+end}
        let tag=x.at("label",default:none)
        block(above:if x.depth==3{7.2pt}else{12pt},{
          set par(first-line-indent:if x.depth==3{3.3mm}else{0mm})
          if tag!=none{[#metadata(none)#tag]}
          if x.depth==3{strong(x.body)}else{emph(x.body)}
          h(1em)
          items.slice(j,k).join()
        })
        i=k
      }else{x}
    }
  }
  write(slots.body)
  if not meta.is_blind and "acknowledgements" in slots{major[Acknowledgements];slots.acknowledgements}
  if "appendix" in slots{write(slots.appendix)}
  if slots.at("bibliography",default:none) not in (none,[]){
    if meta.at("references_separate",default:false){pagebreak(weak:true)}
    major[References]
    render-bib(slots.bibliography,size:9pt,leading:1.5pt,entry-spacing:1.5pt)
  }
}
