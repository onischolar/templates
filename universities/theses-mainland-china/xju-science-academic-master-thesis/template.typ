#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let blind=meta.is_blind
  let s(k)=slots.at(k,default:[])
  let p(k)=if blind{""}else{meta.at(k,default:"")}
  let theme=latin-sans.slice(0,-2)+zh-sans
  let face=zh-serif
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.join("、")
  let sheet=(paper:"a4",margin:30mm)
  let next()=pagebreak(weak:true)
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let ch(n)=n.func()==heading and n.depth==1
  let fol(form)=context align(center,text(counter(page).display(form),font:latin-serif,size:10.5pt))
  let running=context{
    let loc=here()
    let here-section=query(heading.where(level:1)).filter(it=>it.location().page()<=loc.page()).last(default:none)
    if here-section!=none{
      let x=here-section
      let lead=if x.numbering==none{[]}else{[#numbering(x.numbering,..counter(heading).at(x.location()))　]}
      block(width:100%,stroke:(bottom:.4pt),inset:(bottom:3pt),align(center,text([#lead#x.body],font:face,size:10.5pt)))
    }
  }
  let center-line(c,fs:16pt,font:theme)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    text(c,font:font,size:fs,weight:"bold")
  }))
  let fields(items)=grid(columns:(48mm,1fr),row-gutter:6pt,column-gutter:5pt,align:left+top,
    ..items.map(((label,v))=>(label,v)).flatten())
  set document(title:meta.title,author:names)
  show:oni-academic-defaults
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if not blind{
    page(..sheet,header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      text([硕士学位论文],size:15pt,font:theme)
      v(21mm);align(center,image("school-mark.png",width:89mm));v(21mm)
      set text(size:15pt)
      fields((([论文题目（中文）：],strong(meta.title)),([论文题目（英文）：],strong(meta.at("title_en",default:""))),
        ([研 究 生 姓 名：],name),([学　　　　 科：],p("discipline")),([研　究　方　向：],p("research_interest")),([导师姓名及职称：],p("advisor"))))
      v(1fr)
      align(right,block(width:89mm,grid(columns:(37mm,1fr),row-gutter:8pt,[论文答辩日期],p("defense_date"),[学位授予日期],p("award_date"))))
      v(10mm)
    })
  }
  let num(..v)={
    let n=v.pos()
    if n.len()==1{[第 #n.first() 章]}else{numbering("1.1",..n)}
  }
  set heading(numbering:num)
  show heading:it=>context{
    let d=it.level
    let pre=if it.numbering!=none{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]}else{[]}
    if d==1{v(24pt);block(sticky:true,below:18pt,center-line([#pre#it.body],font:if it.body==[Abstract]{latin-sans}else{theme}))}
    else{
      let fs=(14pt,13pt,12pt).at(d - 2,default:12pt)
      set par(first-line-indent:0pt,leading:20pt - fs,spacing:20pt - fs)
      block(sticky:true,above:if d==2{24pt}else{12pt},below:6pt,text([#pre#it.body],font:theme,size:fs,weight:"bold"))
    }
  }
  let end(t,list:true,source:none)=preserve-heading(source,heading(t,numbering:none,outlined:list))
  let keywords(t,v,sep)=if v.len()>0{
    block({set par(first-line-indent:0pt); [#strong(t)#v.join(sep)]})
  }
  let body=kids(slots.body)
  set page(..sheet,header:running,header-ascent:5mm,footer:fol("I"),footer-descent:6mm,numbering:"I")
  counter(page).update(1)
  if "abstract" in slots{end([摘　要],list:false);s("abstract");keywords([关键词：],meta.keywords_list,"; ");next()}
  if "abstract-en" in slots{
    end([Abstract],list:false)
    set text(font:latin-serif,lang:"en")
    s("abstract-en");keywords([Key Words: ],meta.keywords_en_list,"; ");next()
  }
  if body.any(ch){
    end([目　录],list:false)
    {
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      show outline.entry:e => link(e.element.location(),e.indented(e.prefix(),[ #e.body() #box(width:1fr,repeat[·]) #e.page()]))
      outline(title:none,depth:3,indent:1em)
    }
    next()
  }
  if "symbols" in slots{end([主要符号对照表],list:false);s("symbols");next()}
  set page(..sheet,header:{counter(footnote).update(0);running},header-ascent:5mm,footer:fol("1"),footer-descent:6mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  let app-index=counter("xju-grad-appendix")
  let own(kind)=figure.where(kind:kind)
  let reset()={for k in (image,table){counter(own(k)).update(0)};counter(math.equation.where(block:true)).update(0)}
  let grouped(n)={
    let a=app-index.get().first()
    let c=calc.max(1,counter(heading).get().first())
    [#if a>0{numbering("A",a)}else{c}.#n]
  }
  show figure.where(kind:image):set figure(numbering:grouped,supplement:[图])
  show figure.where(kind:table):set figure(numbering:grouped,supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): set block(breakable:true)
  show figure.caption:set text(font:face,size:11pt)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set block(above:6pt,below:12pt)
  show figure.caption:set align(center)
  set math.equation(numbering:n=>[（#grouped(n)）],supplement:[式],number-align:right)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(leading:5pt,first-line-indent:0pt,justify:false)
  show figure.where(kind:table):fg=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let row=table.cell(colspan:h.children.len(),inset:0pt,context if here().page()>fg.location().page() and fg.caption!=none{block(width:100%,inset:(bottom:5pt),{
          align(center,text([表 #numbering(fg.numbering,..counter(own(table)).at(fg.location()))（续）　#fg.caption.body],size:11pt))
        })})
        table(columns:t.columns,table.header(row,table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    fg
  }
  set footnote(numbering:"①")
  show footnote.entry:set text(size:9pt,font:face)
  let parts=body.enumerate().filter(((_,x))=>ch(x)).map(((i,_))=>i)
  if parts.len()==0{slots.body}
  else{
    for x in body.slice(0,parts.first()){x}
    for (i,k) in parts.enumerate(){
      if i>0 or k>0{next()}
      reset()
      for x in body.slice(k,parts.at(i + 1,default:body.len())){x}
    }
  }
  if slots.bibliography not in (none,[]){next();end([参考文献]);render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
  if "appendix" in slots{
    let a=kids(slots.appendix);let i=0
    let pos=a.position(ch)
    if pos!=none{
      let last=a.slice(0,pos).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and a.at(last).func()==(context []).func(){last}else{pos}
      a=a.slice(at,pos)+(a.at(pos),)+a.slice(0,at)+a.slice(pos+1)
    }
    if pos==none{next();app-index.step();reset();end([附录 A]);counter(heading).update((1,))}
    for k in a{
      if ch(k){i+=1;next();app-index.step();reset();end([附录 #numbering("A",i)　#k.body],source:k);counter(heading).update((i,))}
      else{set heading(numbering:"A.1");k}
    }
  }
  if not blind and "acknowledgements" in slots{next();end([致　谢]);s("acknowledgements")}
  if not blind{
    next()
    let decl=[学位论文独创性声明及学位论文知识产权权属声明]
    if p("declaration_pdf")!=""{
      page(margin:0pt,header:none,footer:none,numbering:none,{
        place(top+left,{show heading:hide;end(decl)})
        image("/"+p("declaration_pdf"),page:1,width:100%,height:100%,fit:"contain")
      })
    }
    else{
      place(top+left,{show heading:hide;end(decl)})
      v(24pt);center-line([学位论文独创性声明]);v(18pt)
      [本人声明，所呈交的学位论文系本人在导师指导下独立完成的研究成果。文中依法引用他人的成果，均已做出明确标注或得到许可。论文内容未包含法律意义上已属于他人的任何形式的研究成果，也不包含本人已用于其他学位申请的论文或成果。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示谢意。]
      parbreak()
      [本人如违反上述声明，愿意承担由此引发的一切责任和后果。]
      v(22pt);block({set par(first-line-indent:0pt);[论文作者签名：　　　　　　　　　日期：]})
      v(49pt);center-line([学位论文知识产权权属声明]);v(18pt)
      [本人的学位论文是在学期间在导师指导下完成的，知识产权归属学校。学校享有以任何方式发表、复制、公开阅览、借阅以及申请专利等权利。本人离校后发表或使用学位论文或与该论文直接相关的学术论文或成果时，署名单位仍然为新疆大学。]
      parbreak();[本学位论文属于：]
      block({set par(first-line-indent:0pt);[保　密 □，在　　年　　月解密后适用于本声明。#linebreak()不保密 □。#linebreak()（请在以上方框内打“√”）]})
      v(18pt);block({set par(first-line-indent:0pt);[论文作者签名：　　　　　　　　　日期：#linebreak()导师签名：　　　　　　　　　　　日期：]})
    }
    if "biography" in slots or "publications" in slots{next();end([个人简历、在学期间发表的学术论文与研究成果]);s("biography");parbreak();s("publications")}
  }
}
