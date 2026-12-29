#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let places=authors.map(units).flatten().dedup()
  let marks(a)=units(a).map(x=>str(places.position(y=>y==x)+1)).join(",")
  let sec(k,title)=if has(s(k)){heading(numbering:none,title);s(k);parbreak()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:4pt,spacing:4pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:10pt)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show:oni-figures
  if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  if authors.len()>0{
    block(width:100%,below:6pt,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join(", "))
    for (i,p) in places.enumerate(){block(width:100%,text(size:11pt)[#super(str(i+1)) #p])}
    for a in authors{
      let em=a.at("email",default:"")
      let orcid=a.at("orcid",default:"")
      if has(em) or has(orcid) or a.at("corresponding",default:false){
        block(width:100%,text(size:11pt)[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}: #if has(em){link("mailto:"+em,em)}#if has(orcid){[; ORCID: #orcid]}])
      }
    }
    if has(g("correspondence_address")){block(width:100%,text(size:11pt,g("correspondence_address")))}
  }
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  let groups(c, artwork:false)=if not has(c){()}else{
    c.at("children",default:(c,)).fold(([],),(acc,el)=>{
      if el.func()==parbreak{acc+([],)}
      else if artwork and (el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())){acc+(el,[])}
      else{acc.slice(0,-1)+(acc.last()+el,)}
    }).filter(has)
  }
  let references(c)=if c.func()==ref{(c.target,)}
    else if c.has("children"){c.children.map(references).flatten()}
    else if c.has("body"){references(c.body)}
    else if c.has("child"){references(c.child)}
    else{()}
  let print-narrative(content)=context{
    let art=("figures","tables").map(k=>groups(s(k),artwork:true).enumerate().map(((i,c))=>(key:k,index:i,body:c))).flatten()
    let paragraphs=groups(content)
    let found=query(<ager-artwork-position>).map(m=>m.value)
    let main-found=query(<ager-main-position>).map(m=>m.value)
    let target-first=art.map(chunk=>{
      let token=(chunk.key,chunk.index)
      paragraphs.position(p=>found.any(m=>(m.key,m.index)==token and m.target!=none and m.target in references(p) and found.filter(x=>x.target==m.target).len()==1 and m.target not in main-found))
    })
    let put(i)={
      let chunk=art.at(i)
      show figure:f=>context{
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none)))<ager-artwork-position>])
        f
      }
      chunk.body
      parbreak()
    }
    for (i,p) in paragraphs.enumerate(){
      {
        show figure:f=>context{
          if f.has("label"){pdf.artifact([#metadata(f.label)<ager-main-position>])}
          f
        }
        p
      }
      parbreak()
      for j in range(art.len()).filter(j=>target-first.at(j)==i){put(j)}
    }
    for j in range(art.len()).filter(j=>target-first.at(j)==none){put(j)}
  }
  print-narrative(s("body"))
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(numbering:none)[Acknowledgements]
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(s("funding")){parbreak();s("funding")}
  }
  heading(numbering:none)[Conflicts of interest]
  let coi=s(if named{"competing-interests"}else{"competing-interests-blind"})
  if has(coi){coi}
  else if g("no_competing_interests",d:false){[The authors declare no competing interest.]}
  sec("nomenclature",[Nomenclature])
  if named{sec("data-availability",[Data availability])}
  if not named{sec("data-availability-blind",[Data availability])}
  if named{sec("ai-declaration",[Declaration of AI assistance])}
  if not named{sec("ai-declaration-blind",[Declaration of AI assistance])}
  if has(slots.bibliography) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(slots.bibliography){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else{s("bib_manual")}
  }
  if has(s("appendix")){
    let p=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(p.len()).filter(i=>p.at(i).func()==heading and p.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:p.len())
      for c in (heading,figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:22pt,below:15.6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:table).or(figure.where(kind:image)):set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        if cuts.len()==0{heading[Appendix]}
        p.slice(start,end).join()
      }
    }
  }
}
