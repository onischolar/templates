#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let field(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let author=if blind{()}else{meta.authors.map(a=>a.name)}
  let degree=field("degree",d:"academic-master")
  let degree-title=if degree=="doctor"{[博士学位论文]}else if degree=="professional-master"{[专业硕士学位论文]}else{[硕士学位论文]}
  let larger=field("body_type",d:"small-four-25pt")=="four-28pt"
  let fs=if larger{14pt}else{12pt}
  let bodypitch=if larger{28pt}else{25pt}
  let leading=bodypitch - fs
  let cn=zh-serif+latin-serif
  let hei=zh-sans+latin-serif
  let geo=(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:20mm))
  let middle(c,s:16pt,face:hei,weight:"bold")=align(center,block(width:100%,{
    set text(font:face,size:s,top-edge:s,bottom-edge:0pt,weight:weight)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    c
  }))
  let newpage()=pagebreak(weak:true)
  set document(title:meta.title,author:author)
  set text(font:cn,size:fs,lang:"zh",top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:leading,spacing:leading)
  let cover=field(if blind{"blind_cover_pdf"}else{"cover_pdf"})
  if cover!=""{oni-embed-pdf-pages(cover)}
  page(..geo,header:none,footer:none,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    v(23mm)
    middle([山东师范大学],s:20pt)
    v(14mm)
    middle(degree-title,s:24pt)
    v(16mm)
    middle(meta.title,s:22pt)
    if field("title_en")!=""{v(5pt);middle(field("title_en"),s:18pt,face:latin-serif)}
    v(23mm)
    if not blind{
      let rows=(([作者姓名：],author.join("、")),([学科专业：],field("major")),
       ([指导教师：],field("supervisor")),([培养单位：],field("school")),([完成时间：],field("date")))
      align(center,grid(columns:(30mm,91mm),row-gutter:12pt,align:left+horizon,
        ..rows.map(((label,val))=>(label,block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt),val))).flatten()))
    }
  })
  if not blind and field("declaration_pdf")!=""{
    oni-embed-pdf-pages(field("declaration_pdf"),pages:range(1,int(field("declaration_pdf_pages",d:1))+1))
  }
  let header=middle([山东师范大学学位论文],s:10.5pt,face:cn,weight:"regular")
  let footer=context align(if calc.odd(here().page()){right}else{left},text(font:latin-serif,size:10.5pt,counter(page).display("1")))
  set page(..geo,header:header,header-ascent:7mm,footer:footer,footer-descent:5mm)
  counter(page).update(1)
  set heading(numbering:"1.1")
  let prefix(hd)=if hd.numbering!=none{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.7em)]}
  show heading:hd=>context{
    let n=hd.level
    let sz=(16pt,15pt,14pt,12pt).at(n - 1,default:12pt)
    let c=[#prefix(hd)#hd.body]
    block(above:10pt,below:7pt,sticky:true,{
      if n==1 and hd.numbering==none{middle(c,s:sz)}
      else{
        set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
        text(font:hei,size:sz,top-edge:sz,weight:"bold",c)
      }
    })
  }
  let t(c,listed:true)=heading(c,numbering:none,outlined:listed)
  let part(label,c)={newpage();t(label);c}
  if "abstract" in slots or "abstract-en" in slots{
    t([目录],listed:false)
    context for hd in query(heading).filter(x=>x.outlined and x.level<=3){
      block(link(hd.location(),pad(left:(hd.level - 1)*1.6em,{
        set text(font:cn,size:12pt,top-edge:12pt,bottom-edge:0pt)
        set par(first-line-indent:0pt,leading:16pt,spacing:16pt,justify:false)
        [#prefix(hd)#hd.body#box(width:1fr,repeat[.])#h(.4em)#counter(page).at(hd.location()).first()]
      })))
    }
    newpage()
  }
  if "abstract" in slots{
    t([摘　要]);slots.abstract
    if meta.keywords_list.len()>0{block({set par(first-line-indent:0pt);[#strong[关键词：]#meta.keywords_list.join("；")]})}
    if field("classification")!=""{block({set par(first-line-indent:0pt);[分类号：#field("classification")]})}
    newpage()
  }
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    show heading:hd=>middle(hd.body,face:latin-serif)
    t([Abstract]);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{block({set par(first-line-indent:0pt);[#strong[Keywords:] #meta.keywords_en_list.join("; ")]})}
    newpage()
  }
  let num(n)=numbering("1-1",calc.max(1,counter(heading).get().first()),n)
  set figure(numbering:num)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[　])
  show figure.caption:set align(center)
  show figure.caption:set text(size:if larger{12pt}else{10.5pt})
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set text(size:10.5pt)
  set math.equation(numbering:n=>[(#num(n))],number-align:end)
  set footnote(numbering:"[1]")
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  {
    show heading.where(level:1):hd=>{
      if hd.numbering!=none{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      hd
    }
    slots.body
  }
  if "notes" in slots{part([注释],slots.notes)}
  if not blind and field("video_url")!="" {
    part([视频资料],{
      [链接：#link(field("video_url"))]
      if field("video_code")!=""{parbreak();[提取码：#field("video_code")]}
    })
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){part([参考文献],render-bib(slots.bibliography,size:12pt,leading:16pt,entry-spacing:16pt,hanging-indent:2em))}
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots{pagebreak(weak:true);render-appendix(slots.appendix)}
  if not blind{
    if "publications" in slots{
      part([攻读学位期间发表的学术论著],{set text(size:12pt);set par(leading:16pt,spacing:16pt);slots.publications})
    }
    if "acknowledgements" in slots{
      part([致谢],{set text(size:12pt);set par(leading:16pt,spacing:16pt);slots.acknowledgements})
    }
  }
}
