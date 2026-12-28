#import "/__oni__/prelude.typ": *

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let contributors=if signed {meta.authors}else{()}
  let units=contributors.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  let end-mode=m("note_placement")=="endnote"
  set document(title:meta.title,author:contributors.map(a=>a.name))
  set page(paper:"a4",margin:(x:30mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let mark(n)=if n<=50 {numbering("①",calc.max(1,n))}else{[(#n)]}
  let end-label(n)=label("scientific-socialism-note-"+str(n))
  set footnote(numbering: if end-mode {mark}else{page-footnotes("①")})
  set footnote.entry(separator:if end-mode {[]}else{line(length:35%,stroke:.4pt)},clearance:if end-mode {0pt}else{6pt},gap:if end-mode {0pt}else{3pt},indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show footnote.entry:it=>if end-mode {[]}else{it}
  show footnote:f=>if end-mode {
    context {
      let n=counter(footnote).at(f.location()).first()
      super(link(end-label(n),mark(n)))
    }
  }else{f}
  let line(c,font:zh-serif,size:12pt,weight:"regular",pos:left,above:0pt,below:7pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:pos==left)
    align(pos,c)
  })
  line(meta.title,font:zh-strong,size:20pt,pos:center,below:12pt,sticky:true)
  if has(s("abstract")) {line([#text(font:zh-strong)[摘要：]#s("abstract")],font:zh-kai,size:11pt)}
  if meta.keywords_list.len()>0 {line([#text(font:zh-strong)[关键词：]#meta.keywords_list.join("；")],font:zh-kai,size:11pt)}
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if n.len()==1 {numbering("一、",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else {numbering("（1）",n.last())}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:10pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")) {{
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
    }}
  if signed and has(s("acknowledgements")) {line([致谢：#s("acknowledgements")],size:11pt)}
  if end-mode {
    context {
      let notes=query(footnote)
      if notes.len()>0 {
        line([注释],font:zh-strong,size:12pt,above:10pt,sticky:true)
        for f in notes {
          let n=counter(footnote).at(f.location()).first()
          block(width:100%,{
            set text(font:zh-serif,size:10.5pt)
            set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt,justify:false)
            [#link(f.location(),mark(n))#end-label(n) #f.body]
          })
        }
      }
    }
  }
  if has(s("bib_manual")) {line([补充文献],font:zh-strong,size:11pt,above:8pt,sticky:true); s("bib_manual")}
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    if has(m("title_en")) {line(m("title_en"),font:latin-serif,size:15pt,weight:"bold",pos:center,above:10pt,sticky:true)}
    if has(s("abstract-en")) {line([*Abstract:* #s("abstract-en")],font:latin-serif,size:11pt)}
    if meta.keywords_en_list.len()>0 {line([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif,size:11pt)}
  }
  if signed and (contributors.len()>0 or ("funding","author_bio","author_position","postal_contact","contact_phone","corresponding_info").any(k=>has(m(k)))) {
    line([作者信息],font:zh-strong,size:12pt,above:11pt,sticky:true)
    if contributors.len()>0 {line([作者：#contributors.map(a=>a.name).join("，")],size:11pt)}
    if units.len()>0 {line([工作单位：#units.join("；")],size:11pt)}
    for (k,l) in (("author_bio","作者简介"),("author_position","职务职称"),("postal_contact","通信地址"),("contact_phone","联系电话"),("corresponding_info","通信作者")) {
      if has(m(k)) {line([#l：#m(k)],size:11pt)}
    }
    let emails=contributors.filter(a=>has(a.at("email",default:""))).map(a=>[#a.name：#a.email])
    if emails.len()>0 {line([电子邮箱：#emails.join("；")],size:11pt)}
    if has(m("funding")) {line([基金项目：#m("funding")],size:11pt)}
  }
}
