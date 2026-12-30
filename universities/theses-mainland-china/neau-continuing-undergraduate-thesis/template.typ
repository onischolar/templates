#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let authors=if blind{()}else{meta.authors.map(x=>x.name)}
  let cn=latin-serif+zh-serif
  let hei=zh-strong
  let geo=(paper:"a4",margin:(top:38mm,bottom:48mm,x:24mm))
  let step=15.74pt
  let t(c,n:10.5pt,font:cn,bold:false)=text(c,size:n,font:font,weight:if bold{"bold"}else{"regular"},top-edge:1em,bottom-edge:0pt)
  let row(c,n:10.5pt,font:cn,bold:false,centered:false,indent:0pt,pitch:step,just:false)=block(width:100%,{
    set par(first-line-indent:(amount:indent,all:true),leading:calc.max(0pt,pitch - n),spacing:calc.max(0pt,pitch - n),justify:just)
    if centered{align(center,t(c,n:n,font:font,bold:bold))}else{t(c,n:n,font:font,bold:bold)}
  })
  let next()=pagebreak(weak:true)
  let adult-work=if g("design_report")==true{"高等学历继续教育毕业设计"}else{"高等学历继续教育本科毕业论文"}
  let head=context{
    row(meta.title,n:9pt,pitch:11.5pt,centered:true)
    v(2pt);line(length:100%,stroke:3pt);v(1.1pt);line(length:100%,stroke:.45pt)
  }
  let page-num(fmt)=context align(center,t([#"-"#counter(page).display(fmt)#"-"],n:9pt))
  let abstract-body(c,font:cn)=block(width:100%,{
    set text(size:10.5pt,font:font,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.24pt,spacing:5.24pt,justify:true)
    [#h(21pt)#c]
  })
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:cn,lang:meta.lang_code,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.24pt,spacing:5.24pt,justify:true)
  let cover=page(..geo,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,leading:5.24pt,spacing:5.24pt,justify:false)
    align(center,image("assets/official-wordmark.png",alt:"东北农业大学校名",width:120mm,height:30mm,fit:"contain"))
    row(adult-work,n:26pt,font:zh-kai,centered:true,pitch:30pt)
    v(2*step)
    row(meta.title,n:22pt,font:hei,bold:true,centered:true,pitch:26pt)
    if g("title_en")!=""{row(g("title_en"),n:22pt,font:latin-serif,centered:true,pitch:26pt)}
    v((if meta.title.clusters().len()>20 or g("title_en")!=""{4}else{5})*step)
    let rows=(("所在学院",p("college")),("学生姓名",authors.join("、")),("学生学号",p("student_id")),("指导教师",p("advisor")),("专　　业",p("major")))
    for (k,value) in rows{
      row([#h(5em)#k：#value],n:15pt,font:hei,bold:true,pitch:18pt)
    }
    v(7*step)
    if g("date")!=""{row(g("date"),n:18pt,font:hei,bold:true,centered:true,pitch:22pt)}
    v(5pt)
  })
  cover;cover
  let headings(..v)={
    let ns=v.pos()
    if ns.len()>=5{numbering("(1)",ns.last())}else{numbering("1.1",..ns)}
  }
  set heading(numbering:headings)
  show heading: hd=>context{
    let d=hd.level
    let n=(18pt,15pt,14pt,12pt).at(d - 1,default:10.5pt)
    let lab=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.55em)]}
    let cent=hd.numbering==none and hd.body in ([中文摘要],[Abstract])
    let actual=if hd.body==[中文摘要]{[摘要]}else{hd.body}
    block(sticky:true,width:100%,above:if d==1{9pt}else{4pt},below:if d==1{9pt}else{4pt},
      row(lab+actual,n:n,font:if actual==[Abstract]{latin-serif}else{hei},bold:true,centered:cent,indent:if d==1{0pt}else if d==2{n}else{2*n},pitch:calc.max(step,1.18*n)))
  }
  let front-title(c,source:none)=preserve-heading(source,heading(level:1,numbering:none,outlined:true,c))
  let plot=figure.where(kind:image)
  let tab=figure.where(kind:table)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:cn,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.24pt,spacing:5.24pt)
  show tab:set figure.caption(position:top)
  show table:set text(font:cn,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set table(align:center+horizon,stroke:(_, y)=>(top:if y==0{1.5pt},bottom:if y==0{.5pt}))
  show table:q=>align(center,block(breakable:true,stroke:(bottom:1.5pt),q))
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show regex("[!-~]{42,}"):x=>x.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  let chapter(k,partial,appendix:false)=if partial.len()>0{context{
    let n=calc.max(1,k)
    let ix=if appendix{numbering("A",n)}else{str(n)}
    show plot:set figure(supplement:[图],numbering:i=>[#ix#(if appendix{"."}else{"-"})#i])
    show tab:set figure(supplement:[表],numbering:i=>[#ix.#i])
    set math.equation(numbering:i=>[(#ix#"-"#i)],number-align:right,supplement:[式])
    partial.join()
  }}
  let reset()={counter(plot).update(0);counter(tab).update(0);counter(math.equation).update(0)}
  let split-body(c,app:false)={
    let ns=if c.func()==[].func(){c.children}else{(c,)}
    let k=0;let run=()
    for z in ns{
      if z.func()==heading and z.at("depth",default:1)==1 and z.at("outlined",default:true){
        chapter(k,run,appendix:app)
        if k>0 or app{next()}
        reset()
        k+=1;run=()
        if app{front-title([附录#numbering("A",k)#h(2em)#text(size:0pt)[ ]#z.body],source:z)}else{z}
      }else{run.push(z)}
    }
    if app and k==0{reset();front-title([附录A]);chapter(1,run,appendix:true)}
    else{chapter(k,run,appendix:app)}
  }
  let early(code)=page(..geo,header:head,header-ascent:10mm,footer:page-num("I"),footer-descent:10mm,numbering:"I",code)
  early({
    counter(page).update(1)
    let cn-abstract=slots.at("abstract",default:none)
    let en-abstract=slots.at("abstract-en",default:none)
    if cn-abstract not in (none,[],[ ]) or meta.keywords_list.len()>0 {
      front-title([中文摘要])
      if cn-abstract not in (none,[],[ ]) {abstract-body(cn-abstract)}
      if meta.keywords_list.len()>0{v(step);row([#strong[关键词：]#meta.keywords_list.join("；")])}
      next()
    }
    if en-abstract not in (none,[],[ ]) or meta.keywords_en_list.len()>0 {
      if g("title_en")!=""{row(g("title_en"),n:18pt,font:latin-serif,centered:true,pitch:21pt)}
      front-title([Abstract])
      if en-abstract not in (none,[],[ ]) {abstract-body(en-abstract,font:latin-serif)}
      if meta.keywords_en_list.len()>0{v(step);row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
      next()
    }
    row([目　录],n:18pt,font:hei,bold:true,centered:true,pitch:22pt)
    context{
    let first-body=query(<neau-body>).first(default:none)
    for item in query(heading).filter(h=>h.level<=3 and h.outlined){
      let k=item.level
      let label=if item.numbering==none{[]}else{[#numbering(item.numbering,..counter(heading).at(item.location()))#h(.55em)]}
      let count=counter(page).at(item.location()).first()
      let fmt=if first-body!=none and item.location().page() < first-body.location().page(){"I"}else{"1"}
      set par(first-line-indent:0pt,leading:5.24pt,spacing:5.24pt)
      link(item.location(),block(width:100%,inset:(left:(k - 1)*10.5pt),[
        #t(label+item.body,font:if k==1{hei}else{cn},bold:k==1)
        #box(width:1fr,repeat(gap:1pt,[.]))
        #t(numbering(fmt,count),font:latin-serif)
      ]))
    }
    let signed=query(<neau-signed>).first(default:none)
    if signed!=none{
      link(signed.location(),block(width:100%,[#t([学位论文原创性声明及版权授权书],font:hei,bold:true)
        #box(width:1fr,repeat(gap:1pt,[.]))
        #t(str(signed.location().page() - first-body.location().page() + 1),font:latin-serif)]))
    }
    }
  })
  page(..geo,header:head,header-ascent:10mm,footer:page-num("1"),footer-descent:10mm,numbering:"1",{
    counter(page).update(1)
    [#metadata(none)<neau-body>]
    split-body(slots.body)
    let bib=slots.at("bib_entries",default:())
    if slots.at("bibliography",default:none) not in (none,[],[ ]) {
      next();front-title([参　　考　　文　　献])
      render-bib((slots.at("bib_manual", default: none)),leading:5.24pt,entry-spacing:5.24pt)
    if bib.len()>0{oni-bib-default(entries:bib,leading:5.24pt,entry-spacing:5.24pt)}
    }
    if not blind and "acknowledgements" in slots{
      next();front-title([致　　谢]);slots.acknowledgements
    }
    if "appendix" in slots{
      next()
      let item=slots.appendix
      let xs=if item.func()==[].func(){item.children}else{(item,)}
      let first=xs.position(z=>z.func()==heading and z.at("depth",default:1)==1 and z.at("outlined",default:true))
      if first==none{split-body(item,app:true)}
      else{
        let intro=xs.slice(0,first)
        if intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
        split-body(((xs.at(first),)+intro+xs.slice(first+1)).join(),app:true)
      }
    }
    if not blind and "publications" in slots{
      next();front-title([攻读学位期间取得的学术成果]);slots.publications
    }
  })
  if p("signed_declaration")!=""{
    let pg=if g("signed_two_pages")==true{(1,2)}else{(1,)}
    for i in pg{
      page(paper:"a4",margin:0pt,header:none,footer:none,numbering:none,{
        if i==1{[#metadata(none)<neau-signed>]}
        image("/"+p("signed_declaration"),alt:"已签署的本科毕业论文声明页",page:i,width:210mm,height:297mm,fit:"contain")
      })
    }
  }
}
