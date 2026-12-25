#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  let blind=meta.is_blind
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let name=names.join("、")
  let phd=g("doctoral")==true
  let prof=g("professional")==true
  let level=if phd{"博士"}else{"硕士"}
  let degree=if prof{"专业"+level}else{g("discipline")}
  let cn-title=if g("subtitle")==""{meta.title}else{[#meta.title#linebreak()——#g("subtitle")]}
  let sheet=(paper:"a4",margin:(x:25mm,top:30mm,bottom:25mm))
  let face=zh-serif
  let hei=latin-sans.slice(0,-2)+zh-sans
  let next()=pagebreak(weak:true)
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let ch(n)=n.func()==heading and n.depth==1
  let bare(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let center-line(c,fs:15pt,font:hei,w:"bold")=block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,text(c,font:font,size:fs,weight:w))
  })
  let field(k,v,fs:14pt)=(text(k,size:fs),text(v,size:fs))
  let form(rows)=align(center,block(width:123mm,grid(columns:(45mm,1fr),column-gutter:5mm,row-gutter:7pt,align:left+horizon,..rows)))
  let cover-field(k,v)=(text(k,size:14pt),block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,text(v,size:14pt,weight:"bold"))))
  set document(title:meta.title,author:names)
  show:oni-academic-defaults
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if not blind{
    bare({
      set par(first-line-indent:0pt,leading:4pt,justify:false)
      grid(columns:(1fr,1fr),row-gutter:6pt,[分类号：#g("class_code")],
        if g("confidentiality")!=""{[密级：#g("confidentiality")]}else{[]},
        [学　号：#p("student_id")],[单位代码：10759])
      v(21mm);center-line([石河子大学],fs:30pt)
      v(3mm);center-line(if phd{[博　士　学　位　论　文]}else{[硕　士　学　位　论　文]},fs:24pt,font:zh-kai)
      v(3mm);align(center,image("school-badge.png",width:24mm));v(3mm);center-line(cn-title,fs:22pt);v(1fr)
      form((..cover-field([学 位 申 请 人],name),..cover-field([指 导 教 师],p("advisor")),
        ..if p("advisor2")!=""{cover-field([],p("advisor2"))}else{()},
        ..cover-field(if prof{[申请学位类别]}else{[申请学位门类级别]},degree),
        ..cover-field(if prof{[专 业 名 称]}else{[学科、专业名称]},g("major")),
        ..cover-field(if prof{[研 究 领 域]}else{[研 究 方 向]},g("research")),
        ..cover-field([所 在 学 院],p("department"))))
      v(1fr);center-line([中国·新疆·石河子],fs:14pt,font:face)
      v(3mm);center-line(p("date"),fs:14pt,font:face,w:"regular");v(6mm)
    })
    if g("title_en")!=""{
      bare({
        let line(c,fs:15pt,w:"regular")=center-line(c,fs:fs,font:latin-serif,w:w)
        v(22mm);line(g("title_en"),fs:18pt,w:"bold");v(1fr)
        line([A Dissertation Submitted to]);v(7pt)
        line([Shihezi University],w:"bold");v(7pt)
        line([In Partial Fulfillment of the Requirements]);v(7pt)
        line([for the Degree of]);v(9pt);line(g("degree_en"))
        if p("author_en")!=""{v(16pt);line([By]);v(12pt);line(p("author_en"))}
        if g("research_en")!=""{v(8pt);line([(#g("research_en"))])}
        v(1fr);if p("advisor_en")!=""{line([Dissertation Supervisor: #p("advisor_en")])}
        v(12pt);line(p("date_en"));v(10mm)
      })
    }
    if p("declaration_pdf")!=""{oni-embed-pdf-pages(p("declaration_pdf"),pages:(1,))}
    else{bare({
      v(13mm);center-line([石河子大学学位论文独创性声明及使用授权声明],fs:15pt);v(17pt)
      center-line([学位论文独创性声明]);v(18pt)
      set par(leading:8pt,spacing:8pt)
      [本人所呈交的学位论文是在我导师的指导下进行的研究工作及取得的研究成果。据我所知，除文中已经注明引用的内容外，本论文不包含其他个人已经发表或撰写过的研究成果。对本文的研究做出重要贡献的个人和集体，均已在文中作了明确的说明并表示谢意。]
      v(26pt);block({set par(first-line-indent:0pt);[研究生签名：　　　　　时间：　　年　　月　　日]})
      v(33pt);center-line([使用授权声明]);v(18pt)
      [本人完全了解石河子大学有关保留、使用学位论文的规定，学校有权保留学位论文并向国家主管部门或指定机构送交论文的电子版和纸质版。有权将学位论文在学校图书馆保存并允许被查阅。有权自行或许可他人将学位论文编入有关数据库提供检索服务。有权将学位论文的标题和摘要汇编出版。保密的学位论文在解密后适用本规定。]
      v(30pt);block({set par(first-line-indent:0pt);[研究生签名：　　　　　时间：　　年　　月　　日#linebreak()导师签名：　　　　　　时间：　　年　　月　　日]})
    })}
  }
  let num(..arg)={
    let n=arg.pos()
    if n.len()==1{[第 #n.first() 章]}else{numbering("1.1",..n)}
  }
  let fol(form)=context align(center,text(counter(page).display(form),font:hei,size:9pt))
  let running=context{
    let x=query(heading.where(level:1)).filter(it=>it.location().page()<=here().page()).last(default:none)
    if x!=none{
      let pre=if x.numbering==none{[]}else{[#numbering(x.numbering,..counter(heading).at(x.location()))#h(1em)]}
      block(width:100%,{
        set par(first-line-indent:0pt,justify:false,leading:0pt)
        set text(font:hei,size:9pt)
        grid(columns:(1fr,auto),column-gutter:12pt,[#pre#x.body],[石河子大学#(level+"学位论文")])
      })
    }
  }
  set heading(numbering:num)
  show heading:hx=>context{
    let d=hx.level
    let fs=(15pt,14pt,14pt,12pt).at(d - 1,default:12pt)
    let gap=(32pt,20pt,13pt,10pt).at(d - 1,default:10pt)
    let pre=if hx.numbering!=none{[#numbering(hx.numbering,..counter(heading).at(hx.location()))#h(1em)]}else{[]}
    if d==1{v(gap);block(sticky:true,below:gap,center-line([#pre#hx.body],fs:fs,font:if hx.body==[Abstract]{latin-serif}else{hei}))}
    else{
      set par(first-line-indent:0pt,leading:20pt - fs,spacing:20pt - fs)
      block(sticky:true,above:gap,below:gap,text([#pre#hx.body],font:hei,size:fs,weight:"bold"))
    }
  }
  let end(t,list:true)=heading(t,numbering:none,outlined:list)
  let body=kids(slots.body)
  let kw(t,values,sep)=if values.len()>0{v(8pt);block({set par(first-line-indent:0pt);[#strong(t)#values.join(sep)]})}
  set page(..sheet,header:none,footer:fol("I"),footer-descent:6.1mm,numbering:"I")
  counter(page).update(1)
  if "abstract" in slots{
    end([摘要],list:false);set text(size:10.5pt);set par(leading:7.5pt,spacing:7.5pt)
    s("abstract");kw([关键词：],meta.keywords_list,"；");next()
  }
  if "abstract-en" in slots{
    end([Abstract],list:false);set text(size:10.5pt,font:latin-serif,lang:"en");set par(leading:7.5pt,spacing:7.5pt)
    s("abstract-en");kw([Key words: ],meta.keywords_en_list,"; ");next()
  }
  if body.any(ch){
    end([目录],list:false)
    {
      show outline.entry:e=>link(e.element.location(),e.indented(e.prefix(),[ #e.body() #box(width:1fr,repeat[·]) #e.page()]))
      outline(title:none,depth:3,indent:2em)
    }
    next()
  }
  if "symbols" in slots{end([主要符号表],list:false);s("symbols");next()}
  set page(..sheet,header:running,header-ascent:4.2mm,footer:fol("1"),footer-descent:6.1mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  let ai=counter("shzu-app")
  let own(k)=figure.where(kind:k)
  let reset()={for k in (image,table){counter(own(k)).update(0)};counter(math.equation.where(block:true)).update(0)}
  let grouped(n)={
    let a=ai.get().first()
    let c=calc.max(1,counter(heading).get().first())
    [#if a>0{numbering("A",a)}else{c}-#n]
  }
  show figure.where(kind:image):set figure(numbering:grouped,supplement:[图])
  show figure.where(kind:table):set figure(numbering:grouped,supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
  show figure.caption:set align(center)
  set math.equation(numbering:n=>[（#grouped(n)）],supplement:[式],number-align:right)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(leading:5pt,first-line-indent:0pt,justify:false)
  show figure.where(kind:table):fg=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let rr=table.cell(colspan:h.children.len(),inset:0pt,context if here().page()>fg.location().page() and fg.caption!=none{block(width:100%,inset:(bottom:5pt),{
          align(center,text([表 #numbering(fg.numbering,..counter(own(table)).at(fg.location()))（续）　#fg.caption.body],size:10.5pt))
        })})
        table(columns:t.columns,table.header(rr,table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    fg
  }
  show footnote.entry:set text(font:face,size:9pt)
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
  if slots.at("bibliography",default:none) not in (none,[]){
    next();end([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:5pt,entry-spacing:8pt)
  }
  if "appendix" in slots{
    let a=kids(slots.appendix);let i=0
    let k=a.position(ch)
    if k!=none{
      let last=a.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
      let at=if last!=none and a.at(last).func()==(context []).func(){last}else{k}
      a=a.slice(at,k)+(a.at(k),)+a.slice(0,at)+a.slice(k+1)
    }
    if k==none{next();ai.step();reset();end([附录 A]);counter(heading).update((1,))}
    for x in a{
      if ch(x){i+=1;next();ai.step();reset();labelled-heading(x,end([附录 #numbering("A",i)　#x.body]));counter(heading).update((i,))}
      else{set heading(numbering:"A.1");x}
    }
  }
  if not blind{
    if "acknowledgements" in slots{next();end([致谢]);s("acknowledgements")}
    if "biography" in slots or "publications" in slots{next();end([作者简介]);s("biography");parbreak();s("publications")}
    if "supervisor-review" in slots{
      next();end([导师评阅表])
      form((..field([研究生姓名],name),..field([专业],g("major")),..field([研究方向],g("research"))))
      v(16pt);block[学术评语：];s("supervisor-review")
      v(28pt);align(right,[指导教师签字：　　　　　#linebreak()　　年　　月　　日])
    }
  }
}
