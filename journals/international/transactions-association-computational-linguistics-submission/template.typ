#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let mode=meta.at("document_part",default:"submission")
  let review=mode=="submission"
  let copy=mode=="copyedit"
  let blind=meta.is_blind
  let au=if blind {()} else {meta.authors}
  let s(k)=slots.at(k,default:[])
  let has(c)=c not in (none,[],[ ],"")
  set document(title:meta.title,author:au.map(a=>a.name))
  let ruler(side)=context {
    let start=(counter(page).get().first()-1)*100+side*50
    for i in range(50) {
      let n=start+i
      let num=str(n)
      let label="0"*calc.max(0,3-num.len())+num
      place(top+left,dx:if side==0{13mm}else{189mm},dy:25mm+i*4.94mm,text(font:latin-sans,size:8pt,fill:luma(170),label))
    }
  }
  set page(paper:"a4",margin:25mm,columns:2,
    numbering:if review{"1"}else{none},number-align:center+bottom,
    header:if review{align(center,text(size:10pt)[Confidential TACL submission. DO NOT DISTRIBUTE.])}else{none},
    background:if review{pdf.artifact({ruler(0);ruler(1)})}else{none})
  set columns(gutter:6mm)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:4mm,all:false),leading:if copy{14.3pt}else{2.6pt},spacing:if copy{14.3pt}else{2.6pt})
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:10pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,weight:"bold")
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:if copy{11.7pt}else{2pt})
  set figure(supplement:[Figure])
  set figure.caption(position:bottom)
  show: oni-figures.with(layout:p=>{
    p.words
    align(center,p.body)
    v(5pt,weak:true)
    p.captions
    if p.note!=none{p.note}
    p.footnotes
  })
  show figure: it=>{
    let graphics=query(selector(figure.where(kind:image)).or(figure.where(kind:table)))
    if mode!="appendix" and graphics.len()>0 and graphics.first().location()==it.location(){
      let previous=query(selector(<tacl-par-end>).or(heading).before(it.location()))
      if previous.len()==0 or previous.last().location().page()==1{pagebreak(weak:true)}
    }
    it
  }
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set text(size:10pt)
  set figure.caption(separator:[: ])
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:if copy{13pt}else{2pt},entry-spacing:3pt,hanging-indent:10pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=if ap.has("children"){ap.children}else{(ap,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:10pt,below:5pt,sticky:true,strong([Appendix #letter: #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(start,stop).join()
      }
    }
  }
  if mode=="appendix"{
    appendix()
    bib()
    return
  }
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(x=>x!="").join("; ")
  let front={
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    align(center,text(size:15pt,weight:"bold",meta.title))
    v(12pt)
    if blind{align(center,text(size:12pt,weight:"bold")[Anonymous TACL submission])}
    else if au.len()>0 {
      align(center,grid(columns:calc.min(2,au.len()),align:center+top,column-gutter:12pt,row-gutter:8pt,..au.map(a=>[
        #text(size:12pt,weight:"bold",a.name) #linebreak()
        #text(size:12pt,units(a))
        #if has(a.at("email",default:"")){linebreak();text(size:10pt,a.email)}
      ])))
    }
    v(10pt)
  }
  place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,{
    front
    context v(calc.max(0pt,55mm-measure(front,width:160mm).height))
  }))
  if has(s("abstract")){
    align(center,text(size:12pt,weight:"bold")[Abstract])
    block(width:100%,inset:(left:6mm,right:6mm),{
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:if copy{13pt}else{2pt})
      s("abstract")
    })
  }
  if meta.keywords_list.len()>0{
    block(above:5pt,text(size:9pt,style:"italic")[Keywords are entered separately in the submission system.])
  }
  let body=s("body")
  let parts=if body.has("children"){body.children}else{(body,)}
  for part in parts {
    if part.func()==parbreak {[#metadata(none)<tacl-par-end>]}
    part
  }
  let ethics=s(if blind{"ethics-considerations-blind"}else{"ethics-considerations"})
  if has(ethics){heading(numbering:none,[Ethical Considerations]);ethics}
  if not blind and has(s("acknowledgements")){heading(numbering:none,[Acknowledgments]);s("acknowledgements")}
  bib()
  appendix()
}
