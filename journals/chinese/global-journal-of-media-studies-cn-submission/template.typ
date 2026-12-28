#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let note-mark(n)=if n<=50{numbering("①",n)}else{numbering("1",n)}
  let note-label(n)=label("gjms-endnote-"+str(n))
  let en=meta.lang_code=="en"
  let face=if en{latin-serif}else{zh-serif}
  let body-size=if en{12pt}else{10.5pt}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:face,size:body-size,lang:if en{"en"}else{"zh"},top-edge:body-size,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{4em}else{2em},all:not en),leading:6pt,spacing:6pt,justify:not en)
  set footnote(numbering:note-mark)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),note-mark(n)))
  }
  let front(c,face:face,size:body-size,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left and not en)
      align(pos,c)
    })
  }
  let cover=authors.len()>0 or (not meta.is_blind and (has(m("author_bio")) or has(m("contact")) or has(m("funding")) or has(s("acknowledgements"))))
  let main=has(s("abstract")) or has(s("abstract-en")) or meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0 or has(s("appendix")) or has(s("bibliography"))
  if cover{
    front(meta.title,size:18pt,weight:"bold",pos:center,above:18pt,below:14pt,sticky:true)
    if has(m("title_en")){front(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,below:16pt,sticky:true)}
    if authors.len()>0{
      for a in authors{
        front([#a.name#if has(a.at("name_en",default:"")){[　#text(font:latin-serif,a.name_en)]}],size:12pt,weight:"bold",sticky:true)
        for u in a.at("affiliation_list",default:()){
          if has(u.name){front(u.name)}
          if has(u.at("name_en",default:"")){front(u.name_en,face:latin-serif)}
        }
        if has(a.at("email",default:"")){front(a.email,face:latin-serif)}
      }
    }
    if has(m("author_bio")){front([作者简介：#m("author_bio")])}
    if has(m("contact")){front([联系方式：#m("contact")])}
    if has(m("funding")){front([基金项目：#m("funding")])}
    if has(s("acknowledgements")){front(s("acknowledgements"))}
    if main{pagebreak(weak:true)}
  }
  if not cover or main{front(meta.title,size:18pt,weight:"bold",pos:center,above:10pt,below:12pt,sticky:true)}
  if has(s("abstract")){front([#strong[摘 要：]#s("abstract")],size:10.5pt)}
  if meta.keywords_list.len()>0{front([#strong[关键词：]#meta.keywords_list.join("；")],size:10.5pt)}
  if (not cover or main) and has(m("title_en")){front(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,sticky:true)}
  if has(s("abstract-en")){front([#strong[Abstract: ]#s("abstract-en")],face:latin-serif,size:12pt)}
  if meta.keywords_en_list.len()>0{front([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],face:latin-serif,size:12pt,below:12pt)}
  set heading(numbering:(..v)=>{
    let n=v.pos()
    let patterns=("一、","（一）","1.","（1）","a.")
    numbering(patterns.at(calc.min(n.len()-1,4)),n.last())
  })
  show heading:set text(font:if en{latin-serif}else{zh-strong},size:body-size,weight:"bold")
  show heading.where(level:1):set text(size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:8pt,below:8pt,sticky:true)
  show quote.where(block:true):q=>block(width:100%,above:body-size+6pt,below:body-size+6pt,{
    set text(font:if en{latin-serif}else{zh-kai},size:body-size)
    set par(first-line-indent:0pt)
    pad(left:4em,q.body)
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  context{
    let notes=query(footnote)
    if notes.len()>0 or has(s("notes")){
      front([注释],face:zh-kai,size:10.5pt,above:10pt,sticky:true)
      set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5pt,spacing:5pt,justify:false)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        [#note-mark(n)#note-label(n) #f.body]
        parbreak()
      }
      if has(s("notes")){s("notes")}
    }
  }
  if has(s("bibliography")){
    front([参考文献],face:zh-kai,size:10.5pt,above:12pt,sticky:true)
    {
      set text(font:zh-serif,size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
      render-bib(s("bibliography"))
    }
  }
  if has(s("appendix")){
    {
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }
  }
}
