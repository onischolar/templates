#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind {()}else{meta.authors}
  let unit(a)=a.at("affiliation",default:"")
  let groups=authors.map(unit).filter(has).dedup()
  let address=meta.at("contact_addresses",default:"").split(";")
  let phone=meta.at("contact_phones",default:"").split(";")
  let mark(a)=if has(unit(a)) {super(str(groups.position(x=>x==unit(a))+1))}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(top:.5in,bottom:1in,x:.75in),numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:.8em,bottom-edge:-.2em)
  set par(justify:true,leading:1.55pt,spacing:7.55pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading: set text(size:10pt)
  show heading.where(level:1):h=>block(width:100%,above:18pt,below:6pt,sticky:true,align(center,text(size:10pt,weight:"bold",upper(h.body))))
  show heading.where(level:2):h=>block(width:100%,above:12pt,below:6pt,sticky:true,align(left,text(size:10pt,weight:"regular",h.body)))
  show heading.where(level:3):h=>block(width:100%,above:12pt,below:0pt,sticky:true,pad(left:18pt,strong(h.body)))
  show heading.where(level:4):h=>block(width:100%,above:12pt,below:6pt,sticky:true,emph(h.body))
  show heading.where(level:5):h=>block(width:100%,above:12pt,below:6pt,sticky:true,emph(h.body))
  set figure(gap:6pt,numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true,below:6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.55pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:11.55pt,below:11.55pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt)
  v(90pt)
  if has(meta.title){block(width:100%,below:18pt,sticky:true,align(center,text(size:12pt,weight:"bold",meta.title)))}
  if authors.len()>0{
    align(center,authors.map(a=>[#a.name#mark(a)]).join([, ]))
    for (j,u) in groups.enumerate(){
      let people=authors.enumerate().filter(((i,a))=>unit(a)==u)
      let addresses=people.map(((i,a))=>if has(address.at(i,default:"")){address.at(i)}else{a.at("location",default:"")}).filter(has).dedup()
      let phones=people.map(((i,a))=>if has(phone.at(i,default:"")){phone.at(i)}else{a.at("phone",default:"")}).filter(has).dedup()
      let emails=people.map(((i,a))=>a.at("email",default:"")).filter(has).dedup()
      let ids=people.map(((i,a))=>a.at("orcid",default:"")).filter(has).dedup()
      block(width:100%,above:11.55pt,align(center,{
        set par(first-line-indent:0pt,leading:1.55pt,spacing:1.55pt,justify:false)
        [#super(str(j+1))#u]
        for a in addresses{linebreak();a}
        if phones.len()>0{linebreak();[Phone: #phones.join(", ")]}
        if emails.len()>0{linebreak();[Email: #emails.join(", ")]}
        if ids.len()>0{linebreak();[ORCID: #ids.join(", ")]}
      }))
    }
    let unassigned=authors.filter(a=>not has(unit(a)))
    for a in unassigned{
      if has(a.at("email",default:"")){align(center,[#a.name: #a.email])}
    }
  }
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    s("abstract")
  }
  if meta.keywords_list.len()>0{block(width:100%,above:11.55pt,below:6pt,align(center,[Keywords: #meta.keywords_list.join(", ")]))}
  s("body")
  if has(s("conclusion")){heading(numbering:none)[Conclusions];s("conclusion")}
  if not meta.is_blind and has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.55pt,entry-spacing:6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  if has(s("appendix")){
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let roman=numbering("I",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{roman}else{roman+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):h=>block(width:100%,above:18pt,below:6pt,sticky:true,align(center,strong([APPENDIX #roman#if h.body!=[Appendix]{[. #upper(h.body)]}])))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
}
